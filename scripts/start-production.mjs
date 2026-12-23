#!/usr/bin/env node

import { spawn, spawnSync } from 'node:child_process'
import {
  accessSync,
  closeSync,
  constants,
  existsSync,
  mkdirSync,
  openSync,
  readFileSync,
  renameSync,
  rmSync,
  writeFileSync,
} from 'node:fs'
import { createServer } from 'node:net'
import { homedir } from 'node:os'
import { dirname, join, resolve } from 'node:path'
import { createInterface } from 'node:readline'
import { stripVTControlCharacters } from 'node:util'
import { fileURLToPath } from 'node:url'

const rootDir = resolve(dirname(fileURLToPath(import.meta.url)), '..')
const frontendDir = join(rootDir, 'frontend')
const outputDir = join(frontendDir, '.output')
const outputEntry = join(outputDir, 'server', 'index.mjs')
const logsDir = join(homedir(), 'Library', 'Logs', 'IdolFinder')
const stateFile = join(logsDir, 'production-state.json')
const lockFile = join(logsDir, 'production.lock')
const publicUrlFile = join(logsDir, 'public-url.txt')
const publicUrlsFile = join(logsDir, 'public-urls.txt')
const buildMetaFile = join(outputDir, 'idol-build-meta.json')
const legacyLaunchAgentLabel = 'com.idolfinder.preview'
const legacyLaunchAgentPlist = join(homedir(), 'Library', 'LaunchAgents', `${legacyLaunchAgentLabel}.plist`)
const defaultPort = 3459
const defaultApiPort = 7070
const defaultNgrokUrl = 'https://dwarf-backspace-nineteen.ngrok-free.dev'
const defaultProviderIds = ['tailscale', 'cloudflared', 'ngrok', 'pinggy', 'localhost.run']
const providerLabels = {
  tailscale: 'Tailscale Funnel',
  cloudflared: 'Cloudflare Quick Tunnel (QUIC)',
  ngrok: 'ngrok',
  pinggy: 'Pinggy (SSH 443)',
  'localhost.run': 'localhost.run (SSH)',
}
const tunnelStatusLabels = {
  starting: '启动中',
  up: '可用',
  broken: '坏掉',
  failed: '启动失败',
}
const healthHeaders = {
  accept: 'application/json',
  'ngrok-skip-browser-warning': 'true',
  'user-agent': 'IdolFinder-HealthCheck/1.0',
}

let shuttingDown = false
let shutdownPromise = null
let lockHeld = false
let serverState = null
const tunnelEntries = new Map()
const liveChildren = new Set()
let temporaryFileSequence = 0

function isExecutable(filePath) {
  try {
    accessSync(filePath, constants.X_OK)
    return true
  } catch {
    return false
  }
}

function findExecutable(candidates) {
  const pathEntries = String(process.env.PATH || '').split(':').filter(Boolean)
  for (const candidate of candidates.filter(Boolean)) {
    if (candidate.includes('/')) {
      if (existsSync(candidate) && isExecutable(candidate)) {
        return candidate
      }
      continue
    }
    for (const entry of pathEntries) {
      const fullPath = join(entry, candidate)
      if (existsSync(fullPath) && isExecutable(fullPath)) {
        return fullPath
      }
    }
  }
  return null
}

function findProjectNode() {
  if (process.env.IDOL_NODE_BIN && isExecutable(process.env.IDOL_NODE_BIN)) {
    return process.env.IDOL_NODE_BIN
  }
  let requestedVersion = ''
  try {
    requestedVersion = readFileSync(join(rootDir, '.nvmrc'), 'utf8').trim().replace(/^v/, '')
  } catch {
  }
  if (!/^\d+\.\d+\.\d+$/.test(requestedVersion)) {
    return process.execPath
  }
  const candidates = [
    join(homedir(), '.nvm', 'versions', 'node', `v${requestedVersion}`, 'bin', 'node'),
    join(homedir(), '.local', 'share', 'fnm', 'node-versions', `v${requestedVersion}`, 'installation', 'bin', 'node'),
  ]
  return candidates.find((candidate) => existsSync(candidate) && isExecutable(candidate)) || process.execPath
}

const nodeBin = findProjectNode()
const runtimePath = `${dirname(nodeBin)}${process.env.PATH ? `:${process.env.PATH}` : ''}`
const npmBin = process.env.IDOL_NPM_BIN || findExecutable([join(dirname(nodeBin), 'npm'), 'npm'])
const dockerBin = process.env.IDOL_DOCKER_BIN || findExecutable(['/usr/local/bin/docker', '/opt/homebrew/bin/docker', 'docker'])
const cloudflaredBin = process.env.IDOL_CLOUDFLARED_BIN || findExecutable(['/opt/homebrew/bin/cloudflared', '/usr/local/bin/cloudflared', 'cloudflared'])
const ngrokBin = process.env.IDOL_NGROK_BIN || findExecutable(['/opt/homebrew/bin/ngrok', '/usr/local/bin/ngrok', 'ngrok'])
const tailscaleBin = process.env.IDOL_TAILSCALE_BIN || findExecutable(['/usr/local/bin/tailscale', '/Applications/Tailscale.app/Contents/MacOS/Tailscale', 'tailscale'])
const sshBin = process.env.IDOL_SSH_BIN || findExecutable(['/usr/bin/ssh', '/opt/homebrew/bin/ssh', 'ssh'])
const launchctlBin = findExecutable(['/bin/launchctl', 'launchctl'])

function readDotEnv() {
  let content
  try {
    content = readFileSync(join(rootDir, '.env'), 'utf8')
  } catch {
    return {}
  }
  const values = {}
  for (const rawLine of content.split(/\r?\n/)) {
    const line = rawLine.trim()
    if (!line || line.startsWith('#')) {
      continue
    }
    const match = line.match(/^(?:export\s+)?([A-Za-z_][A-Za-z0-9_]*)\s*=\s*(.*)$/)
    if (!match) {
      continue
    }
    let value = match[2].trim()
    if ((value.startsWith('"') && value.endsWith('"')) || (value.startsWith("'") && value.endsWith("'"))) {
      value = value.slice(1, -1)
    }
    values[match[1]] = value
  }
  return values
}

const dotEnv = readDotEnv()

function runtimeEnvironment(extra = {}) {
  return {
    ...process.env,
    PATH: runtimePath,
    ...extra,
  }
}

function timestamp() {
  return new Date().toLocaleTimeString('zh-CN', { hour12: false })
}

function log(message) {
  process.stdout.write(`[${timestamp()}] ${message}\n`)
}

function warn(message) {
  process.stderr.write(`[${timestamp()}] ${message}\n`)
}

function cleanOutput(rawValue) {
  return stripVTControlCharacters(String(rawValue)).replace(/\r/g, '')
}

function redact(rawValue) {
  return cleanOutput(rawValue)
    .trim()
    .replace(/((?:authtoken|token|secret|password|api[_-]?key)\s*[=:]\s*)[^\s"']+/gi, '$1[redacted]')
    .replace(/(authorization:\s*(?:bearer|basic)\s+)[^\s]+/gi, '$1[redacted]')
}

function sleep(ms) {
  return new Promise((resolvePromise) => setTimeout(resolvePromise, ms))
}

async function interruptibleSleep(ms) {
  const deadline = Date.now() + ms
  while (!shuttingDown && Date.now() < deadline) {
    await sleep(Math.min(250, Math.max(1, deadline - Date.now())))
  }
}

function normalizeUrl(value) {
  const trimmed = String(value).trim().replace(/[),.;\]}'"]+$/g, '')
  const parsed = new URL(trimmed)
  if (parsed.protocol !== 'http:' && parsed.protocol !== 'https:') {
    throw new Error('unsupported protocol')
  }
  return parsed.origin
}

function containsText(value, target) {
  if (typeof value === 'string') {
    return value.includes(target)
  }
  if (Array.isArray(value)) {
    return value.some((item) => containsText(item, target))
  }
  if (value && typeof value === 'object') {
    return Object.values(value).some((item) => containsText(item, target))
  }
  return false
}

function firstLine(message) {
  return String(message).split('\n')[0].slice(0, 400)
}

function printHelp() {
  process.stdout.write(`Idol Finder 生产端一键构建、启动与多公网入口

用法：
  ./scripts/start-production.mjs [选项]

选项：
  --port <端口>          本地生产服务端口，默认 ${defaultPort}
  --api-port <端口>      Javalin 后端端口，默认 ${defaultApiPort}
  --providers <列表>     同时启动的公网工具，逗号分隔
                         可选：${defaultProviderIds.join(', ')}
  --skip-build           跳过构建，直接使用现有 frontend/.output
  --no-tunnel            只启动本机生产服务，不建立公网映射
  -h, --help             显示帮助

环境变量：
  IDOL_PORT              同 --port
  IDOL_API_PORT          同 --api-port
  IDOL_NODE_BIN          指定运行 Nuxt 的 Node 可执行文件
  IDOL_TUNNEL_PROVIDERS  同 --providers
  IDOL_NGROK_URL         ngrok 固定域名，设为 none 时使用随机域名
  IDOL_NGROK_CONFIG      ngrok 配置文件路径
  IDOL_CLOUDFLARE_PROTOCOL  Cloudflare 传输协议，默认 quic
  IDOL_HEALTH_INTERVAL_MS 链接状态检查间隔，默认 12000
  IDOL_HEALTH_FAILURES    连续失败多少次后标记为坏掉，默认 2
`)
}

function applyOption(options, name, value) {
  if (name === '--port') {
    options.port = Number(value)
    return
  }
  if (name === '--api-port') {
    options.apiPort = Number(value)
    return
  }
  if (name === '--providers') {
    options.providers = String(value).split(',').map((item) => item.trim()).filter(Boolean)
    return
  }
  throw new Error(`未知参数：${name}`)
}

function parseArgs(argv) {
  const options = {
    port: Number(process.env.IDOL_PORT || process.env.PORT || defaultPort),
    apiPort: Number(process.env.IDOL_API_PORT || process.env.API_PORT || dotEnv.API_PORT || defaultApiPort),
    build: true,
    tunnel: true,
    providers: String(process.env.IDOL_TUNNEL_PROVIDERS || defaultProviderIds.join(',')).split(',').map((item) => item.trim()).filter(Boolean),
    help: false,
  }
  for (let index = 0; index < argv.length; index += 1) {
    const argument = argv[index]
    if (argument === '-h' || argument === '--help') {
      options.help = true
      continue
    }
    if (argument === '--skip-build' || argument === '--no-build') {
      options.build = false
      continue
    }
    if (argument === '--no-tunnel') {
      options.tunnel = false
      continue
    }
    if (argument === '--port' || argument === '--api-port' || argument === '--providers') {
      const value = argv[index + 1]
      if (!value) {
        throw new Error(`${argument} 缺少参数`)
      }
      index += 1
      applyOption(options, argument, value)
      continue
    }
    const equalsIndex = argument.indexOf('=')
    if (argument.startsWith('--') && equalsIndex !== -1) {
      applyOption(options, argument.slice(0, equalsIndex), argument.slice(equalsIndex + 1))
      continue
    }
    throw new Error(`未知参数：${argument}`)
  }
  if (options.help) {
    return options
  }
  if (!Number.isInteger(options.port) || options.port < 1 || options.port > 65535) {
    throw new Error('端口必须是 1-65535 的整数')
  }
  if (!Number.isInteger(options.apiPort) || options.apiPort < 1 || options.apiPort > 65535) {
    throw new Error('后端端口必须是 1-65535 的整数')
  }
  if (options.providers.length === 0) {
    options.providers = [...defaultProviderIds]
  }
  options.providers = [...new Set(options.providers)]
  const invalid = options.providers.find((id) => !providerLabels[id])
  if (invalid) {
    throw new Error(`不支持的隧道工具：${invalid}。可选：${defaultProviderIds.join(', ')}`)
  }
  return options
}

function readPositiveIntegerEnv(name, fallback, min, max) {
  const rawValue = process.env[name]
  if (rawValue === undefined || rawValue === '') {
    return fallback
  }
  const value = Number(rawValue)
  if (!Number.isInteger(value) || value < min || value > max) {
    warn(`${name} 无效，使用默认值 ${fallback}`)
    return fallback
  }
  return value
}

function runCapture(command, args, timeout = 6000) {
  return spawnSync(command, args, {
    encoding: 'utf8',
    stdio: ['ignore', 'pipe', 'pipe'],
    timeout,
  })
}

function readState() {
  try {
    return JSON.parse(readFileSync(stateFile, 'utf8'))
  } catch {
    return null
  }
}

function writeTextAtomic(filePath, content) {
  mkdirSync(dirname(filePath), { recursive: true })
  temporaryFileSequence += 1
  const temporaryFile = `${filePath}.${process.pid}.${temporaryFileSequence}.tmp`
  writeFileSync(temporaryFile, content)
  renameSync(temporaryFile, filePath)
}

function writeState(state) {
  writeTextAtomic(stateFile, `${JSON.stringify(state, null, 2)}\n`)
}

function removeState() {
  rmSync(stateFile, { force: true })
  rmSync(publicUrlFile, { force: true })
  rmSync(publicUrlsFile, { force: true })
}

function tunnelStatusText(status) {
  return tunnelStatusLabels[status] || status
}

function serializeTunnelEntry(entry) {
  return {
    id: entry.id,
    label: entry.label,
    url: entry.url,
    pid: Number.isInteger(entry.pid) ? entry.pid : null,
    status: entry.status,
    reason: entry.reason,
    updatedAt: entry.updatedAt,
  }
}

function syncStateAndLinks() {
  const state = readState()
  if (!state) {
    return
  }
  const tunnels = [...tunnelEntries.values()].map(serializeTunnelEntry)
  const primary = tunnels.find((tunnel) => tunnel.status === 'up' && tunnel.url) || null
  const lines = tunnels.map((tunnel) => {
    const parts = [`[${tunnelStatusText(tunnel.status)}]`, tunnel.label]
    if (tunnel.url) {
      parts.push(tunnel.url)
    }
    if (tunnel.reason) {
      parts.push(`· ${firstLine(tunnel.reason)}`)
    }
    return parts.join('  ')
  })
  writeTextAtomic(publicUrlsFile, `${lines.join('\n')}${lines.length ? '\n' : ''}`)
  if (primary) {
    writeTextAtomic(publicUrlFile, `${primary.url}\n`)
  } else {
    rmSync(publicUrlFile, { force: true })
  }
  writeState({
    ...state,
    tunnels,
    tunnelProvider: primary?.id || null,
    tunnelPid: primary?.pid || null,
    publicUrl: primary?.url || null,
    updatedAt: new Date().toISOString(),
  })
}

function setTunnelStatus(entry, status, reason = '') {
  const changed = entry.status !== status || entry.reason !== reason
  entry.status = status
  entry.reason = reason
  entry.updatedAt = new Date().toISOString()
  syncStateAndLinks()
  return changed
}

function processAlive(pid) {
  if (!Number.isInteger(pid) || pid <= 0) {
    return false
  }
  try {
    process.kill(pid, 0)
    return true
  } catch (error) {
    return error.code === 'EPERM'
  }
}

function processCommand(pid) {
  const result = runCapture('ps', ['-p', String(pid), '-o', 'command='], 2000)
  return result.status === 0 ? result.stdout.trim() : ''
}

async function stopPid(pid) {
  if (!processAlive(pid)) {
    return
  }
  try {
    process.kill(pid, 'SIGTERM')
  } catch {
  }
  const deadline = Date.now() + 4000
  while (Date.now() < deadline) {
    if (!processAlive(pid)) {
      return
    }
    await sleep(200)
  }
  try {
    process.kill(pid, 'SIGKILL')
  } catch {
  }
}

function acquireLock() {
  mkdirSync(logsDir, { recursive: true })
  for (let attempt = 0; attempt < 2; attempt += 1) {
    try {
      const descriptor = openSync(lockFile, 'wx')
      writeFileSync(descriptor, `${process.pid}\n`)
      closeSync(descriptor)
      lockHeld = true
      return
    } catch (error) {
      if (error.code !== 'EEXIST') {
        throw error
      }
      let ownerPid = null
      try {
        ownerPid = Number(readFileSync(lockFile, 'utf8').trim())
      } catch {
      }
      if (Number.isInteger(ownerPid) && ownerPid > 0 && ownerPid !== process.pid && processAlive(ownerPid) && processCommand(ownerPid).includes('start-production.mjs')) {
        throw new Error(`已有生产启动脚本正在运行（PID ${ownerPid}），请先停止它`)
      }
      rmSync(lockFile, { force: true })
    }
  }
  throw new Error('无法获取生产启动锁')
}

function releaseLock() {
  if (!lockHeld) {
    return
  }
  try {
    const ownerPid = Number(readFileSync(lockFile, 'utf8').trim())
    if (ownerPid === process.pid) {
      rmSync(lockFile, { force: true })
    }
  } catch {
  }
  lockHeld = false
}

function isManagedServerProcess(pid, state) {
  if (!processAlive(pid)) {
    return false
  }
  const command = processCommand(pid)
  return command.includes(outputEntry)
    || command.includes(`${nodeBin} server/index.mjs`)
    || command.includes('node server/index.mjs')
}

function isManagedTunnelProcess(pid, state) {
  if (!Number.isInteger(pid) || !processAlive(pid) || !state.port) {
    return false
  }
  const command = processCommand(pid)
  if (command.includes('cloudflared') && command.includes(`http://127.0.0.1:${state.port}`)) {
    return true
  }
  if (command.includes('ngrok') && command.includes(`ngrok http ${state.port}`)) {
    return true
  }
  return command.includes('ssh')
    && command.includes(`127.0.0.1:${state.port}`)
    && (command.includes('pinggy.io') || command.includes('localhost.run'))
}

async function cleanupStaleProcesses() {
  const state = readState()
  if (state) {
    const tunnelPids = new Set()
    if (Array.isArray(state.tunnels)) {
      for (const tunnel of state.tunnels) {
        if (Number.isInteger(tunnel.pid)) {
          tunnelPids.add(tunnel.pid)
        }
      }
    }
    if (Number.isInteger(state.tunnelPid)) {
      tunnelPids.add(state.tunnelPid)
    }
    await Promise.all([...tunnelPids].map(async (pid) => {
      if (isManagedTunnelProcess(pid, state)) {
        log(`清理上次遗留的公网映射 PID ${pid}...`)
        await stopPid(pid)
      }
    }))
    if (isManagedServerProcess(state.serverPid, state)) {
      log(`清理上次遗留的生产服务 PID ${state.serverPid}...`)
      await stopPid(state.serverPid)
    }
  }
  removeState()
}

async function cleanupLegacyLaunchAgent(port) {
  if (!launchctlBin || typeof process.getuid !== 'function') {
    return
  }
  let plistContent
  try {
    plistContent = readFileSync(legacyLaunchAgentPlist, 'utf8')
  } catch {
    return
  }
  if (!plistContent.includes(rootDir) || !plistContent.includes(`<string>${port}</string>`)) {
    return
  }
  const service = `gui/${process.getuid()}/${legacyLaunchAgentLabel}`
  const info = runCapture(launchctlBin, ['print', service], 3000)
  if (info.status !== 0) {
    rmSync(legacyLaunchAgentPlist, { force: true })
    return
  }
  log(`检测到旧版预览服务 ${legacyLaunchAgentLabel}（端口 ${port}），正在卸载...`)
  const boot = runCapture(launchctlBin, ['bootout', service], 8000)
  if (boot.status !== 0) {
    warn(`旧版预览服务未卸载：${firstLine(boot.stderr || boot.stdout || 'launchctl 执行失败')}`)
    return
  }
  rmSync(legacyLaunchAgentPlist, { force: true })
  await sleep(500)
}

function canListen(port) {
  return new Promise((resolvePromise) => {
    const tester = createServer()
    tester.once('error', () => resolvePromise(false))
    tester.listen({ host: '127.0.0.1', port, exclusive: true }, () => {
      tester.close(() => resolvePromise(true))
    })
  })
}

async function checkHealthEndpoint(baseUrl, timeoutMs = 4000) {
  try {
    const response = await fetch(`${baseUrl.replace(/\/+$/, '')}/api/health`, {
      headers: healthHeaders,
      signal: AbortSignal.timeout(timeoutMs),
    })
    if (!response.ok) {
      return false
    }
    const data = await response.json()
    return data?.status === 'ok'
  } catch {
    return false
  }
}

async function checkHomepage(baseUrl, timeoutMs = 8000) {
  try {
    const response = await fetch(`${baseUrl.replace(/\/+$/, '')}/`, {
      headers: { ...healthHeaders, accept: 'text/html' },
      signal: AbortSignal.timeout(timeoutMs),
    })
    if (!response.ok) {
      return false
    }
    const html = await response.text()
    return html.includes('Idol Finder')
  } catch {
    return false
  }
}

async function ensureBackend(options) {
  const baseUrl = `http://127.0.0.1:${options.apiPort}`
  if (!options.build && await checkHealthEndpoint(baseUrl, 3000)) {
    log(`Javalin 后端正常：${baseUrl}`)
    return
  }
  if (!dockerBin || !existsSync(join(rootDir, 'compose.yaml'))) {
    throw new Error('Javalin 后端未就绪，且无法通过 Docker Compose 自动启动')
  }
  log(options.build ? '正在构建并启动 Javalin 后端...' : 'Javalin 后端未就绪，正在启动容器...')
  const composeArgs = ['compose', 'up', '-d']
  if (options.build) {
    composeArgs.push('--build')
  }
  const result = spawnSync(dockerBin, composeArgs, {
    cwd: rootDir,
    stdio: 'inherit',
    env: {
      ...process.env,
      API_PORT: String(options.apiPort),
    },
    timeout: options.build ? 300000 : 120000,
  })
  if (result.error) {
    throw new Error(`Docker Compose 启动失败：${result.error.message}`)
  }
  if (result.status !== 0) {
    throw new Error('Docker Compose 启动失败，请检查 Docker Desktop 与容器日志')
  }
  const deadline = Date.now() + 60000
  while (Date.now() < deadline && !shuttingDown) {
    if (await checkHealthEndpoint(baseUrl, 3000)) {
      log(`Javalin 后端已就绪：${baseUrl}`)
      return
    }
    await sleep(1000)
  }
  throw new Error(`Javalin 后端在 60 秒内未就绪：${baseUrl}/api/health`)
}

async function buildFrontend(options) {
  if (!options.build) {
    if (!existsSync(outputEntry)) {
      throw new Error('未找到 frontend/.output，请去掉 --skip-build 后重试')
    }
    try {
      const buildMeta = JSON.parse(readFileSync(buildMetaFile, 'utf8'))
      if (Number.isInteger(buildMeta.apiPort) && buildMeta.apiPort !== options.apiPort) {
        throw new Error(`当前构建包绑定的后端端口为 ${buildMeta.apiPort}，与 --api-port ${options.apiPort} 不一致，请去掉 --skip-build 重新构建`)
      }
    } catch (error) {
      if (error.message.startsWith('当前构建包绑定')) {
        throw error
      }
    }
    log('已跳过构建，使用现有 frontend/.output')
    return
  }
  if (!npmBin) {
    throw new Error('未找到 npm，无法构建前端')
  }
  if (!existsSync(join(frontendDir, 'node_modules'))) {
    log('未找到 frontend/node_modules，开始安装依赖...')
    const hasLockfile = existsSync(join(frontendDir, 'package-lock.json'))
    const install = spawnSync(npmBin, [hasLockfile ? 'ci' : 'install', '--no-audit', '--no-fund'], {
      cwd: frontendDir,
      stdio: 'inherit',
      env: runtimeEnvironment(),
      timeout: 300000,
    })
    if (install.error) {
      throw new Error(`前端依赖安装失败：${install.error.message}`)
    }
    if (install.status !== 0) {
      throw new Error('前端依赖安装失败')
    }
  }
  log('开始构建 Nuxt 生产包...')
  const build = spawnSync(npmBin, ['run', 'build'], {
    cwd: frontendDir,
    stdio: 'inherit',
    env: runtimeEnvironment({
      NUXT_API_BASE: `http://127.0.0.1:${options.apiPort}`,
    }),
    timeout: 300000,
  })
  if (build.error) {
    throw new Error(`Nuxt 构建失败：${build.error.message}`)
  }
  if (build.status !== 0) {
    throw new Error('Nuxt 构建失败')
  }
  if (!existsSync(outputEntry)) {
    throw new Error('构建完成但未找到 frontend/.output/server/index.mjs')
  }
  writeTextAtomic(buildMetaFile, `${JSON.stringify({ apiPort: options.apiPort, builtAt: new Date().toISOString() }, null, 2)}\n`)
  log('Nuxt 生产包构建完成')
}

function spawnTracked(command, args, options) {
  const child = spawn(command, args, options)
  liveChildren.add(child)
  const cleanup = () => liveChildren.delete(child)
  child.once('exit', cleanup)
  child.once('error', cleanup)
  return child
}

async function startServer(options) {
  const child = spawnTracked(nodeBin, [outputEntry], {
    cwd: outputDir,
    env: runtimeEnvironment({
      NODE_ENV: 'production',
      NUXT_HOST: '127.0.0.1',
      NUXT_PORT: String(options.port),
      NITRO_HOST: '127.0.0.1',
      NITRO_PORT: String(options.port),
      NUXT_API_BASE: `http://127.0.0.1:${options.apiPort}`,
      NUXT_PUBLIC_API_BASE: '',
    }),
    stdio: ['ignore', 'pipe', 'pipe'],
  })
  const state = {
    child,
    exited: false,
    exitInfo: null,
    recentLines: [],
    exitPromise: null,
  }
  state.exitPromise = new Promise((resolveExit) => {
    let resolved = false
    const finish = (info) => {
      if (resolved) {
        return
      }
      resolved = true
      state.exited = true
      state.exitInfo = info
      resolveExit(info)
    }
    child.once('error', (error) => finish({ code: null, signal: null, error }))
    child.once('exit', (code, signal) => finish({ code, signal, error: null }))
  })
  const handleLine = (line) => {
    const cleaned = redact(line).slice(0, 500)
    if (!cleaned) {
      return
    }
    state.recentLines.push(cleaned)
    if (state.recentLines.length > 60) {
      state.recentLines.shift()
    }
    if (!shuttingDown) {
      process.stdout.write(`[nuxt] ${cleaned}\n`)
    }
  }
  createInterface({ input: child.stdout }).on('line', handleLine)
  createInterface({ input: child.stderr }).on('line', handleLine)
  const deadline = Date.now() + 45000
  while (Date.now() < deadline && !shuttingDown) {
    if (state.exited) {
      const info = state.exitInfo || {}
      const detail = state.recentLines.slice(-8).map((line) => `\n  | ${line}`).join('')
      throw new Error(`生产服务启动失败${info.code !== null && info.code !== undefined ? `（code ${info.code}）` : ''}${detail}`)
    }
    const localBase = `http://127.0.0.1:${options.port}`
    if (await checkHealthEndpoint(localBase, 3000) && await checkHomepage(localBase, 5000)) {
      writeState({
        port: options.port,
        apiPort: options.apiPort,
        serverPid: child.pid,
        tunnelPid: null,
        tunnels: [],
        startedAt: new Date().toISOString(),
      })
      return state
    }
    await sleep(700)
  }
  try {
    child.kill('SIGTERM')
  } catch {
  }
  throw new Error(`生产服务未在 45 秒内就绪，请检查端口 ${options.port} 与构建日志`)
}

function startProcessTunnel(config) {
  return new Promise((resolvePromise, rejectPromise) => {
    let child
    try {
      child = spawnTracked(config.command, config.args, {
        cwd: rootDir,
        env: process.env,
        stdio: ['ignore', 'pipe', 'pipe'],
      })
    } catch (error) {
      rejectPromise(error)
      return
    }
    const recentLines = []
    let settled = false
    let exitInfo = null
    let exitResolve
    let timeoutTimer = null
    const exitPromise = new Promise((resolveExit) => {
      exitResolve = resolveExit
    })
    const stop = async () => {
      if (exitInfo) {
        return
      }
      try {
        child.kill('SIGTERM')
      } catch {
      }
      const exited = await Promise.race([
        exitPromise.then(() => true),
        sleep(4000).then(() => false),
      ])
      if (!exited && !exitInfo) {
        try {
          child.kill('SIGKILL')
        } catch {
        }
        await Promise.race([exitPromise, sleep(1000)])
      }
    }
    const rejectWith = async (message) => {
      if (settled) {
        return
      }
      settled = true
      clearTimeout(timeoutTimer)
      await stop()
      const tail = recentLines.slice(-12)
      const detail = tail.length ? `\n${tail.map((line) => `  | ${line}`).join('\n')}` : ''
      rejectPromise(new Error(`${message}${detail}`))
    }
    const resolveWithUrl = (url) => {
      if (settled || exitInfo || shuttingDown) {
        return
      }
      settled = true
      clearTimeout(timeoutTimer)
      resolvePromise({
        id: config.id,
        label: config.label,
        url,
        isProcess: true,
        pid: child.pid,
        child,
        exitPromise,
        stop,
        lastLines: () => recentLines.slice(-15),
        get exited() {
          return Boolean(exitInfo)
        },
        get exitInfo() {
          return exitInfo
        },
      })
    }
    const handleLine = (rawLine) => {
      const cleaned = cleanOutput(rawLine).trim()
      if (!cleaned) {
        return
      }
      const safeLine = redact(cleaned).slice(0, 500)
      recentLines.push(safeLine)
      if (recentLines.length > 80) {
        recentLines.shift()
      }
      if (settled || exitInfo || shuttingDown) {
        return
      }
      for (const rawUrl of config.extractUrls(cleaned)) {
        try {
          const normalized = normalizeUrl(rawUrl)
          resolveWithUrl(normalized)
          break
        } catch {
        }
      }
    }
    createInterface({ input: child.stdout }).on('line', handleLine)
    createInterface({ input: child.stderr }).on('line', handleLine)
    const finishExit = (code, signal, error) => {
      if (exitInfo) {
        return
      }
      exitInfo = { code, signal, error }
      exitResolve(exitInfo)
      if (!settled) {
        const reason = error?.message || `映射进程退出${code !== null ? `（code ${code}）` : ''}${signal ? `（${signal}）` : ''}`
        rejectWith(reason)
      }
    }
    child.once('error', (error) => finishExit(null, null, error))
    child.once('exit', (code, signal) => finishExit(code, signal, null))
    timeoutTimer = setTimeout(() => {
      rejectWith(`在 ${Math.round(config.readyTimeoutMs / 1000)} 秒内未输出公网地址`)
    }, config.readyTimeoutMs)
  })
}

function extractTryCloudflareUrls(line) {
  return [...line.matchAll(/https:\/\/[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.trycloudflare\.com\b/gi)].map((match) => match[0])
}

function extractNgrokUrls(line) {
  try {
    const event = JSON.parse(line)
    if (event?.msg === 'started tunnel' && typeof event.url === 'string') {
      return [event.url]
    }
  } catch {
  }
  return []
}

function extractPinggyUrls(line) {
  const urls = []
  for (const match of line.matchAll(/https:\/\/[a-zA-Z0-9.-]+/g)) {
    try {
      const hostname = new URL(match[0]).hostname.toLowerCase()
      if (!hostname.includes('pinggy')) {
        continue
      }
      if (hostname === 'pinggy.io' || hostname.endsWith('.pinggy.io')) {
        continue
      }
      urls.push(match[0])
    } catch {
    }
  }
  return urls
}

function extractLocalhostRunUrls(line) {
  return [...line.matchAll(/https:\/\/[a-z0-9-]+(?:\.[a-z0-9-]+)*\.lhr\.life\b/gi)].map((match) => match[0])
}

const providers = {
  tailscale: {
    id: 'tailscale',
    label: providerLabels.tailscale,
    async start(port) {
      if (!tailscaleBin) {
        throw new Error('未安装 Tailscale CLI')
      }
      const statusResult = runCapture(tailscaleBin, ['status', '--json'], 6000)
      if (statusResult.error) {
        throw new Error(`Tailscale 状态读取失败：${statusResult.error.message}`)
      }
      if (statusResult.status !== 0) {
        throw new Error(`Tailscale 未运行：${redact(statusResult.stderr || statusResult.stdout || 'status failed')}`)
      }
      let status
      try {
        status = JSON.parse(statusResult.stdout)
      } catch {
        throw new Error('Tailscale 状态无法解析')
      }
      if (status.BackendState !== 'Running') {
        throw new Error(`Tailscale 尚未登录或未连接（${status.BackendState}）`)
      }
      const funnelResult = runCapture(tailscaleBin, ['funnel', 'status', '--json'], 6000)
      if (funnelResult.status !== 0) {
        throw new Error('Tailscale Funnel 未配置')
      }
      let funnelStatus
      try {
        funnelStatus = JSON.parse(funnelResult.stdout)
      } catch {
        funnelStatus = funnelResult.stdout
      }
      if (!containsText(funnelStatus, `127.0.0.1:${port}`) && !containsText(funnelStatus, `localhost:${port}`)) {
        throw new Error(`Tailscale Funnel 未指向端口 ${port}`)
      }
      const dnsName = String(status.Self?.DNSName || '').replace(/\.$/, '')
      if (!dnsName) {
        throw new Error('Tailscale 未分配设备域名')
      }
      const url = `https://${dnsName}`
      return {
        id: 'tailscale',
        label: providerLabels.tailscale,
        url,
        isProcess: false,
        pid: null,
        child: null,
        exitPromise: new Promise(() => {
        }),
        stop: async () => {
        },
        lastLines: () => [],
        exited: false,
        exitInfo: null,
      }
    },
  },
  cloudflared: {
    id: 'cloudflared',
    label: providerLabels.cloudflared,
    start(port) {
      if (!cloudflaredBin) {
        return Promise.reject(new Error('未安装 cloudflared'))
      }
      const protocol = process.env.IDOL_CLOUDFLARE_PROTOCOL || 'quic'
      return startProcessTunnel({
        id: 'cloudflared',
        label: providerLabels.cloudflared,
        command: cloudflaredBin,
        args: ['tunnel', '--url', `http://127.0.0.1:${port}`, '--no-autoupdate', '--protocol', protocol, '--loglevel', 'info'],
        extractUrls: extractTryCloudflareUrls,
        readyTimeoutMs: 45000,
      })
    },
  },
  ngrok: {
    id: 'ngrok',
    label: providerLabels.ngrok,
    start(port) {
      if (!ngrokBin) {
        return Promise.reject(new Error('未安装 ngrok'))
      }
      const configPath = process.env.IDOL_NGROK_CONFIG || join(homedir(), 'Library', 'Application Support', 'ngrok', 'ngrok.yml')
      const args = ['http', String(port), '--log', 'stdout', '--log-format', 'json', '--log-level', 'info']
      if (existsSync(configPath)) {
        args.push('--config', configPath)
      }
      const configuredUrl = Object.prototype.hasOwnProperty.call(process.env, 'IDOL_NGROK_URL')
        ? process.env.IDOL_NGROK_URL.trim()
        : defaultNgrokUrl
      if (configuredUrl && configuredUrl.toLowerCase() !== 'none') {
        args.push('--url', configuredUrl)
      }
      return startProcessTunnel({
        id: 'ngrok',
        label: providerLabels.ngrok,
        command: ngrokBin,
        args,
        extractUrls: extractNgrokUrls,
        readyTimeoutMs: 30000,
      })
    },
  },
  pinggy: {
    id: 'pinggy',
    label: providerLabels.pinggy,
    start(port) {
      if (!sshBin) {
        return Promise.reject(new Error('未找到 ssh'))
      }
      return startProcessTunnel({
        id: 'pinggy',
        label: providerLabels.pinggy,
        command: sshBin,
        args: [
          '-T',
          '-p',
          '443',
          '-o',
          'BatchMode=yes',
          '-o',
          'StrictHostKeyChecking=accept-new',
          '-o',
          'ExitOnForwardFailure=yes',
          '-o',
          'ServerAliveInterval=15',
          '-o',
          'ServerAliveCountMax=3',
          '-o',
          'ConnectTimeout=10',
          '-o',
          'LogLevel=ERROR',
          '-R',
          `0:127.0.0.1:${port}`,
          'a.pinggy.io',
        ],
        extractUrls: extractPinggyUrls,
        readyTimeoutMs: 35000,
      })
    },
  },
  'localhost.run': {
    id: 'localhost.run',
    label: providerLabels['localhost.run'],
    start(port) {
      if (!sshBin) {
        return Promise.reject(new Error('未找到 ssh'))
      }
      return startProcessTunnel({
        id: 'localhost.run',
        label: providerLabels['localhost.run'],
        command: sshBin,
        args: [
          '-T',
          '-o',
          'BatchMode=yes',
          '-o',
          'StrictHostKeyChecking=accept-new',
          '-o',
          'ExitOnForwardFailure=yes',
          '-o',
          'ServerAliveInterval=15',
          '-o',
          'ServerAliveCountMax=3',
          '-o',
          'ConnectTimeout=10',
          '-o',
          'LogLevel=ERROR',
          '-R',
          `80:127.0.0.1:${port}`,
          'nokey@localhost.run',
        ],
        extractUrls: extractLocalhostRunUrls,
        readyTimeoutMs: 35000,
      })
    },
  },
}

function printTunnelTable(title, options) {
  const entries = [...tunnelEntries.values()]
  const primary = entries.find((entry) => entry.status === 'up' && entry.url)
  const lines = [
    '',
    '='.repeat(72),
    title,
    `本地端口：127.0.0.1:${options.port}`,
  ]
  for (const entry of entries) {
    lines.push(`[${tunnelStatusText(entry.status)}] ${entry.label}`)
    if (entry.url) {
      lines.push(`       ${entry.url}`)
    }
    if (entry.reason) {
      lines.push(`       原因：${firstLine(entry.reason)}`)
    }
  }
  lines.push(`兼容主地址（public-url.txt）：${primary?.url || '暂无可用链接'}`)
  lines.push(`全部链接状态：${publicUrlsFile}`)
  lines.push('按 Ctrl+C 停止生产服务与全部公网入口')
  lines.push('='.repeat(72), '')
  process.stdout.write(lines.join('\n'))
}

async function monitorTunnelEntry(entry, options, health, staggerIndex) {
  const tunnel = entry.tunnel
  let publicFailures = 0
  let localFailures = 0
  let homepageFailures = 0
  let healthyChecks = 0
  const threshold = health.failures
  const interval = health.interval
  const markBroken = (reason, force = false) => {
    if (entry.status === 'broken' && !force) {
      return
    }
    setTunnelStatus(entry, 'broken', reason)
    warn(`[坏掉] ${entry.label}${entry.url ? `：${entry.url}` : ''}（${firstLine(reason)}）`)
  }
  const markUp = () => {
    if (entry.status === 'up') {
      return
    }
    setTunnelStatus(entry, 'up', '')
    log(`[恢复可用] ${entry.label}${entry.url ? `：${entry.url}` : ''}`)
  }
  if (staggerIndex > 0) {
    await interruptibleSleep(Math.min(4000, staggerIndex * 800))
  }
  while (!shuttingDown) {
    if (serverState?.exited) {
      markBroken('本地生产服务已退出', true)
      return
    }
    if (tunnel.isProcess) {
      const outcome = await Promise.race([
        tunnel.exitPromise.then((info) => ({ type: 'exit', info })),
        interruptibleSleep(interval).then(() => ({ type: 'tick' })),
      ])
      if (shuttingDown) {
        return
      }
      if (outcome.type === 'exit') {
        const code = outcome.info?.code
        const signal = outcome.info?.signal
        markBroken(`映射进程退出${code !== null && code !== undefined ? `（code ${code}）` : ''}${signal ? `（${signal}）` : ''}`, true)
        return
      }
    } else {
      await interruptibleSleep(interval)
      if (shuttingDown) {
        return
      }
    }
    if (serverState?.exited) {
      markBroken('本地生产服务已退出', true)
      return
    }
    if (await checkHealthEndpoint(entry.url, 8000)) {
      publicFailures = 0
      localFailures = 0
      healthyChecks += 1
      if (healthyChecks % 5 === 0 || homepageFailures >= 2) {
        if (await checkHomepage(entry.url, 10000)) {
          homepageFailures = 0
        } else {
          homepageFailures += 1
          if (homepageFailures >= 2) {
            markBroken('公网首页连续检查失败')
          }
        }
      }
      if (homepageFailures < 2) {
        markUp()
      }
      continue
    }
    if (!await checkHealthEndpoint(`http://127.0.0.1:${options.port}`, 3000)) {
      localFailures += 1
      publicFailures = 0
      if (localFailures >= threshold) {
        markBroken('本地生产服务健康检查连续失败')
      }
      continue
    }
    localFailures = 0
    publicFailures += 1
    if (publicFailures >= threshold) {
      markBroken(`公网健康检查连续 ${threshold} 次失败`)
    }
  }
}

async function runAllTunnels(options) {
  const providerIds = options.providers
  const health = {
    failures: readPositiveIntegerEnv('IDOL_HEALTH_FAILURES', 2, 1, 20),
    interval: readPositiveIntegerEnv('IDOL_HEALTH_INTERVAL_MS', 12000, 3000, 3600000),
  }
  tunnelEntries.clear()
  for (const id of providerIds) {
    tunnelEntries.set(id, {
      id,
      label: providerLabels[id],
      status: 'starting',
      url: null,
      pid: null,
      reason: '',
      updatedAt: new Date().toISOString(),
      tunnel: null,
    })
  }
  syncStateAndLinks()
  log(`同时启动全部公网工具：${providerIds.map((id) => providerLabels[id]).join('、')}`)
  for (const entry of tunnelEntries.values()) {
    log(`[启动中] ${entry.label}`)
  }
  await Promise.all(providerIds.map(async (id) => {
    const entry = tunnelEntries.get(id)
    try {
      const tunnel = await providers[id].start(options.port)
      if (shuttingDown) {
        await tunnel.stop()
        return
      }
      entry.tunnel = tunnel
      entry.url = tunnel.url
      entry.pid = Number.isInteger(tunnel.pid) ? tunnel.pid : null
      setTunnelStatus(entry, 'up', '')
      log(`[可用] ${entry.label}：${entry.url}`)
    } catch (error) {
      if (shuttingDown) {
        return
      }
      const lines = String(error.message).split('\n')
      const reason = firstLine(lines[0] || '启动失败')
      setTunnelStatus(entry, 'failed', reason)
      warn(`[启动失败] ${entry.label}：${reason}`)
      for (const line of lines.slice(1).slice(-5)) {
        warn(`  ${line}`)
      }
    }
  }))
  if (shuttingDown) {
    return
  }
  printTunnelTable('全部公网入口已同时启动，当前链接状态', options)
  let staggerIndex = 0
  const monitorTasks = []
  for (const entry of tunnelEntries.values()) {
    if (entry.tunnel) {
      monitorTasks.push(monitorTunnelEntry(entry, options, health, staggerIndex))
      staggerIndex += 1
    }
  }
  if (monitorTasks.length === 0) {
    warn('当前没有可用的公网入口，本地生产服务仍在运行；按 Ctrl+C 停止')
    while (!shuttingDown && !serverState?.exited) {
      await sleep(1000)
    }
    if (!shuttingDown && serverState?.exited) {
      throw new Error('本地生产服务已退出')
    }
    return
  }
  await Promise.all(monitorTasks)
  if (shuttingDown) {
    return
  }
  if (serverState?.exited) {
    throw new Error('本地生产服务已退出')
  }
  printTunnelTable('全部公网入口均已坏掉；本地生产服务仍在运行', options)
  log('按 Ctrl+C 停止本地生产服务')
  while (!shuttingDown && !serverState?.exited) {
    await sleep(1000)
  }
  if (!shuttingDown && serverState?.exited) {
    throw new Error('本地生产服务已退出')
  }
}

async function shutdown(reason) {
  if (shutdownPromise) {
    return shutdownPromise
  }
  shuttingDown = true
  shutdownPromise = (async () => {
    const ownsRuntime = lockHeld || Boolean(serverState || tunnelEntries.size)
    if (!ownsRuntime) {
      return
    }
    if (reason !== 'server-exit' || serverState || tunnelEntries.size) {
      log(`正在停止（${reason}）...`)
    }
    const tunnelsToStop = [...tunnelEntries.values()].filter((entry) => entry.tunnel)
    await Promise.all(tunnelsToStop.map(async (entry) => {
      try {
        await entry.tunnel.stop()
      } catch {
      }
    }))
    tunnelEntries.clear()
    for (const child of [...liveChildren]) {
      if (child.exitCode === null && child.signalCode === null) {
        try {
          child.kill('SIGTERM')
        } catch {
        }
      }
    }
    if (serverState && !serverState.exited) {
      try {
        serverState.child.kill('SIGTERM')
      } catch {
      }
      await Promise.race([serverState.exitPromise, sleep(4000)])
      if (!serverState.exited) {
        try {
          serverState.child.kill('SIGKILL')
        } catch {
        }
        await Promise.race([serverState.exitPromise, sleep(1000)])
      }
    }
    for (const child of [...liveChildren]) {
      if (child.exitCode === null && child.signalCode === null) {
        try {
          child.kill('SIGKILL')
        } catch {
        }
      }
    }
    if (lockHeld) {
      removeState()
      releaseLock()
    }
    if (ownsRuntime) {
      log('已停止生产服务与公网映射')
    }
  })()
  return shutdownPromise
}

async function main() {
  const options = parseArgs(process.argv.slice(2))
  if (options.help) {
    printHelp()
    return
  }
  log('Idol Finder 生产端一键启动')
  log(`本地生产端口：127.0.0.1:${options.port}`)
  if (nodeBin !== process.execPath) {
    log(`已按 .nvmrc 选择 Node：${nodeBin}`)
  }
  acquireLock()
  await cleanupLegacyLaunchAgent(options.port)
  await cleanupStaleProcesses()
  if (!await canListen(options.port)) {
    throw new Error(`端口 ${options.port} 已被其他进程占用，请使用 --port 指定其他端口`)
  }
  await ensureBackend(options)
  await buildFrontend(options)
  serverState = await startServer(options)
  log(`生产服务已就绪：http://127.0.0.1:${options.port}`)
  if (!options.tunnel) {
    log('已跳过公网映射；按 Ctrl+C 停止')
    while (!shuttingDown && !serverState.exited) {
      await sleep(1000)
    }
    if (!shuttingDown && serverState.exited) {
      throw new Error('本地生产服务已退出')
    }
    return
  }
  await runAllTunnels(options)
}

for (const signal of ['SIGINT', 'SIGTERM', 'SIGHUP']) {
  process.on(signal, () => {
    shutdown(signal).finally(() => process.exit(0))
  })
}

main().catch(async (error) => {
  warn(error.message)
  await shutdown('server-exit')
  process.exitCode = 1
})
