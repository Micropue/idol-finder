package com.idolfinder.admin;

import java.time.Duration;
import java.util.HashMap;
import java.util.Iterator;
import java.util.Map;

final class LoginRateLimiter {
    private static final int MAX_TRACKED_CLIENTS = 512;

    private final int maxPerClient;
    private final int maxGlobal;
    private final long windowMillis;
    private final Map<String, Window> clients = new HashMap<>();
    private Window global = new Window(0, 0);

    LoginRateLimiter(int maxPerClient, int maxGlobal, Duration window) {
        if (maxPerClient <= 0 || maxGlobal <= 0 || window == null || window.isZero()) {
            throw new IllegalArgumentException("登录限流配置无效");
        }
        this.maxPerClient = maxPerClient;
        this.maxGlobal = maxGlobal;
        this.windowMillis = window.toMillis();
    }

    synchronized boolean tryAcquire(String rawClientKey) {
        return tryAcquire(rawClientKey, System.currentTimeMillis());
    }

    synchronized boolean tryAcquire(String rawClientKey, long nowMillis) {
        cleanup(nowMillis);
        String clientKey = normalizeClientKey(rawClientKey);
        Window globalWindow = activeWindow(global, nowMillis);
        if (globalWindow == null || globalWindow.count >= maxGlobal) {
            return false;
        }
        Window storedClientWindow = clients.get(clientKey);
        Window clientWindow = storedClientWindow == null
                ? null
                : activeWindow(storedClientWindow, nowMillis);
        if (clientWindow == null) {
            if (clients.size() >= MAX_TRACKED_CLIENTS) {
                return false;
            }
            clientWindow = new Window(nowMillis, 0);
            clients.put(clientKey, clientWindow);
        }
        if (clientWindow.count >= maxPerClient) {
            return false;
        }
        global = new Window(globalWindow.startedAt(), globalWindow.count() + 1);
        clientWindow.increment();
        return true;
    }

    private Window activeWindow(Window current, long nowMillis) {
        if (current == null || nowMillis - current.startedAt() >= windowMillis) {
            return new Window(nowMillis, 0);
        }
        return current;
    }

    private void cleanup(long nowMillis) {
        Iterator<Map.Entry<String, Window>> iterator = clients.entrySet().iterator();
        while (iterator.hasNext()) {
            Window window = iterator.next().getValue();
            if (nowMillis - window.startedAt() >= windowMillis) {
                iterator.remove();
            }
        }
    }

    private static String normalizeClientKey(String value) {
        if (value == null || value.isBlank()) {
            return "unknown";
        }
        String stripped = value.strip();
        return stripped.length() <= 64 ? stripped : stripped.substring(0, 64);
    }

    private static final class Window {
        private final long startedAt;
        private int count;

        private Window(long startedAt, int count) {
            this.startedAt = startedAt;
            this.count = count;
        }

        private long startedAt() {
            return startedAt;
        }

        private int count() {
            return count;
        }

        private void increment() {
            count++;
        }
    }
}
