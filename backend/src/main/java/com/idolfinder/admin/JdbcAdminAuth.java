package com.idolfinder.admin;

import com.idolfinder.admin.AdminAuth.AdminLogin;
import com.idolfinder.admin.AdminAuth.AdminSession;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;

import javax.sql.DataSource;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Statement;
import java.sql.Timestamp;
import java.time.Duration;
import java.time.Instant;
import java.util.Base64;
import java.util.Optional;
import java.util.UUID;

public final class JdbcAdminAuth implements AdminAuth {
    private static final Logger LOGGER = LoggerFactory.getLogger(JdbcAdminAuth.class);

    private static final int MAX_USERNAME_LENGTH = 64;
    private static final int MAX_PASSWORD_LENGTH = 256;
    private static final int MIN_NEW_PASSWORD_LENGTH = 8;
    private static final int MAX_FAILED_ATTEMPTS = 8;
    private static final Duration LOCK_DURATION = Duration.ofMinutes(15);
    private static final Duration SESSION_DURATION = Duration.ofHours(8);
    private static final Duration SESSION_RETENTION = Duration.ofDays(7);
    private static final Duration LOG_RETENTION = Duration.ofDays(90);
    private static final int CLEANUP_BATCH_SIZE = 1_000;
    private static final int TOKEN_BYTES = 32;
    private static final int TOKEN_LENGTH = 43;
    private static final String LOGIN_FAILED_MESSAGE = "用户名或密码错误";
    private static final String LOGIN_LOCKED_MESSAGE = "登录尝试过多，请稍后再试";

    private static final String FIND_USER_SQL = """
            SELECT
                id,
                username,
                password_hash,
                display_name,
                role,
                is_active,
                failed_login_attempts,
                locked_until,
                token_version
            FROM users
            WHERE username = ?
              AND deleted_at IS NULL
            FOR UPDATE
            """;

    private static final String RESET_LOGIN_FAILURES_SQL = """
            UPDATE users
            SET failed_login_attempts = 0,
                locked_until = NULL,
                last_login_at = ?,
                last_login_ip = ?
            WHERE id = ?
            """;

    private static final String RECORD_LOGIN_FAILURE_SQL = """
            UPDATE users
            SET failed_login_attempts = ?,
                locked_until = ?
            WHERE id = ?
            """;

    private static final String INSERT_SESSION_SQL = """
            INSERT INTO admin_sessions (
                user_id,
                token_hash,
                csrf_token,
                token_version,
                expires_at,
                last_used_at,
                ip_address,
                user_agent
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """;

    private static final String AUTHENTICATE_SQL = """
            SELECT
                s.id AS session_id,
                s.csrf_token,
                u.id AS user_id,
                u.username,
                u.display_name,
                u.role
            FROM admin_sessions s
            JOIN users u ON u.id = s.user_id
            WHERE s.token_hash = ?
              AND s.revoked_at IS NULL
              AND s.expires_at > ?
              AND s.token_version = u.token_version
              AND u.is_active = TRUE
              AND u.deleted_at IS NULL
              AND u.role IN ('ADMIN', 'EDITOR')
            """;

    private static final String INSERT_LOG_SQL = """
            INSERT INTO admin_logs (
                user_id,
                operator_username,
                action,
                entity_type,
                entity_id,
                result,
                summary,
                ip_address
            ) VALUES (?, ?, ?, ?, ?, ?, ?, ?)
            """;

    private final DataSource dataSource;
    private final PasswordHasher passwordHasher;
    private final SecureRandom secureRandom = new SecureRandom();
    private final String dummyPasswordHash;

    public JdbcAdminAuth(DataSource dataSource) {
        this(dataSource, new PasswordHasher());
    }

    JdbcAdminAuth(DataSource dataSource, PasswordHasher passwordHasher) {
        this.dataSource = dataSource;
        this.passwordHasher = passwordHasher;
        this.dummyPasswordHash = passwordHasher.hash("dummy-" + UUID.randomUUID());
    }

    @Override
    public AdminLogin login(
            String rawUsername,
            String password,
            String ipAddress,
            String userAgent
    ) {
        String username = rawUsername == null ? "" : rawUsername.strip();
        if (username.isEmpty() || password == null || password.isEmpty()) {
            throw AdminException.badRequest("请输入用户名和密码");
        }
        if (username.length() > MAX_USERNAME_LENGTH
                || password.length() > MAX_PASSWORD_LENGTH) {
            throw AdminException.badRequest("用户名或密码格式无效");
        }

        Instant now = Instant.now();
        String safeIp = sanitizeIp(ipAddress);
        String safeAgent = sanitizeUserAgent(userAgent);

        try (Connection connection = dataSource.getConnection()) {
            connection.setAutoCommit(false);
            AdminLogin result = null;
            AdminException pendingFailure = null;

            try {
                UserRow user = findUserForUpdate(connection, username);
                if (user == null) {
                    passwordHasher.verify(password, dummyPasswordHash);
                    insertLog(
                            connection,
                            null,
                            safeOperatorUsername(username),
                            "LOGIN",
                            "AUTH",
                            null,
                            "FAILURE",
                            "后台登录失败",
                            safeIp
                    );
                    pendingFailure = AdminException.unauthorized(LOGIN_FAILED_MESSAGE);
                } else if (user.lockedUntil() != null
                        && user.lockedUntil().toInstant().isAfter(now)) {
                    insertLog(
                            connection,
                            user.id(),
                            user.username(),
                            "LOGIN",
                            "AUTH",
                            user.id(),
                            "FAILURE",
                            "账号锁定期间尝试登录",
                            safeIp
                    );
                    pendingFailure = AdminException.tooManyRequests(LOGIN_LOCKED_MESSAGE);
                } else if (!user.active() || !passwordHasher.verify(password, user.passwordHash())) {
                    boolean lockExpired = user.lockedUntil() != null
                            && !user.lockedUntil().toInstant().isAfter(now);
                    int previousAttempts = lockExpired ? 0 : user.failedLoginAttempts();
                    int failedAttempts = previousAttempts + 1;
                    Timestamp lockedUntil = failedAttempts >= MAX_FAILED_ATTEMPTS
                            ? Timestamp.from(now.plus(LOCK_DURATION))
                            : null;
                    updateLoginFailure(connection, user.id(), failedAttempts, lockedUntil);
                    insertLog(
                            connection,
                            user.id(),
                            user.username(),
                            "LOGIN",
                            "AUTH",
                            user.id(),
                            "FAILURE",
                            failedAttempts >= MAX_FAILED_ATTEMPTS
                                    ? "连续登录失败，账号已临时锁定"
                                    : "后台登录失败",
                            safeIp
                    );
                    pendingFailure = failedAttempts >= MAX_FAILED_ATTEMPTS
                            ? AdminException.tooManyRequests(LOGIN_LOCKED_MESSAGE)
                            : AdminException.unauthorized(LOGIN_FAILED_MESSAGE);
                } else {
                    String sessionToken = generateToken();
                    String csrfToken = generateToken();
                    Timestamp expiresAt = Timestamp.from(now.plus(SESSION_DURATION));
                    Timestamp nowTimestamp = Timestamp.from(now);

                    long sessionId = insertSession(
                            connection,
                            user,
                            sessionToken,
                            csrfToken,
                            expiresAt,
                            nowTimestamp,
                            safeIp,
                            safeAgent
                    );
                    resetLoginFailures(connection, user.id(), nowTimestamp, safeIp);
                    insertLog(
                            connection,
                            user.id(),
                            user.username(),
                            "LOGIN",
                            "AUTH",
                            user.id(),
                            "SUCCESS",
                            "登录后台",
                            safeIp
                    );
                    cleanupSecurityRecords(connection, nowTimestamp);

                    AdminUser adminUser = new AdminUser(
                            user.id(),
                            user.username(),
                            user.displayName(),
                            user.role()
                    );
                    result = new AdminLogin(
                            sessionToken,
                            new AdminSession(sessionId, adminUser, csrfToken)
                    );
                }

                connection.commit();
            } catch (SQLException | RuntimeException exception) {
                connection.rollback();
                throw exception;
            }

            if (pendingFailure != null) {
                throw pendingFailure;
            }
            if (result == null) {
                throw new IllegalStateException("后台登录未生成会话");
            }
            return result;
        } catch (AdminException exception) {
            throw exception;
        } catch (SQLException exception) {
            throw databaseFailure("后台登录失败", exception);
        }
    }

    @Override
    public Optional<AdminSession> authenticate(String sessionToken) {
        byte[] tokenHash = hashSessionToken(sessionToken);
        if (tokenHash == null) {
            return Optional.empty();
        }

        Timestamp now = Timestamp.from(Instant.now());
        try (Connection connection = dataSource.getConnection();
             PreparedStatement statement = connection.prepareStatement(AUTHENTICATE_SQL)) {
            statement.setBytes(1, tokenHash);
            statement.setTimestamp(2, now);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return Optional.empty();
                }

                long sessionId = resultSet.getLong("session_id");
                AdminUser user = new AdminUser(
                        resultSet.getLong("user_id"),
                        resultSet.getString("username"),
                        resultSet.getString("display_name"),
                        resultSet.getString("role")
                );
                AdminSession session = new AdminSession(
                        sessionId,
                        user,
                        resultSet.getString("csrf_token")
                );
                updateLastUsed(connection, sessionId, now);
                return Optional.of(session);
            }
        } catch (SQLException exception) {
            throw databaseFailure("后台会话校验失败", exception);
        }
    }

    @Override
    public void logout(String sessionToken, String ipAddress) {
        byte[] tokenHash = hashSessionToken(sessionToken);
        if (tokenHash == null) {
            return;
        }
        String safeIp = sanitizeIp(ipAddress);

        try (Connection connection = dataSource.getConnection()) {
            connection.setAutoCommit(false);
            try {
                SessionOwner owner = findSessionOwner(connection, tokenHash);
                if (owner == null) {
                    connection.rollback();
                    return;
                }
                Timestamp now = Timestamp.from(Instant.now());
                try (PreparedStatement statement = connection.prepareStatement("""
                        UPDATE admin_sessions
                        SET revoked_at = ?
                        WHERE id = ?
                          AND revoked_at IS NULL
                        """)) {
                    statement.setTimestamp(1, now);
                    statement.setLong(2, owner.sessionId());
                    statement.executeUpdate();
                }
                insertLog(
                        connection,
                        owner.userId(),
                        owner.username(),
                        "LOGOUT",
                        "AUTH",
                        owner.userId(),
                        "SUCCESS",
                        "退出后台",
                        safeIp
                );
                connection.commit();
            } catch (SQLException | RuntimeException exception) {
                connection.rollback();
                throw exception;
            }
        } catch (SQLException exception) {
            throw databaseFailure("退出后台失败", exception);
        }
    }

    @Override
    public void changePassword(
            AdminUser actor,
            String currentPassword,
            String newPassword,
            String ipAddress
    ) {
        if (actor == null) {
            throw AdminException.unauthorized("登录状态已失效");
        }
        if (currentPassword == null || currentPassword.isEmpty()
                || currentPassword.length() > MAX_PASSWORD_LENGTH
                || newPassword == null
                || newPassword.length() < MIN_NEW_PASSWORD_LENGTH
                || newPassword.length() > MAX_PASSWORD_LENGTH) {
            throw AdminException.badRequest("密码长度不符合要求");
        }

        String safeIp = sanitizeIp(ipAddress);
        try (Connection connection = dataSource.getConnection()) {
            connection.setAutoCommit(false);
            try {
                UserRow user = findUserForUpdateById(connection, actor.id());
                if (user == null || !user.active()) {
                    throw AdminException.unauthorized("登录状态已失效");
                }
                if (!passwordHasher.verify(currentPassword, user.passwordHash())) {
                    throw AdminException.badRequest("当前密码不正确");
                }

                String newPasswordHash = passwordHasher.hash(newPassword);
                Timestamp now = Timestamp.from(Instant.now());
                try (PreparedStatement statement = connection.prepareStatement("""
                        UPDATE users
                        SET password_hash = ?,
                            token_version = token_version + 1,
                            failed_login_attempts = 0,
                            locked_until = NULL
                        WHERE id = ?
                        """)) {
                    statement.setString(1, newPasswordHash);
                    statement.setLong(2, user.id());
                    statement.executeUpdate();
                }
                try (PreparedStatement statement = connection.prepareStatement("""
                        UPDATE admin_sessions
                        SET revoked_at = ?
                        WHERE user_id = ?
                          AND revoked_at IS NULL
                        """)) {
                    statement.setTimestamp(1, now);
                    statement.setLong(2, user.id());
                    statement.executeUpdate();
                }
                insertLog(
                        connection,
                        user.id(),
                        user.username(),
                        "UPDATE",
                        "USER",
                        user.id(),
                        "SUCCESS",
                        "修改登录密码",
                        safeIp
                );
                connection.commit();
            } catch (SQLException | RuntimeException exception) {
                connection.rollback();
                throw exception;
            }
        } catch (AdminException exception) {
            throw exception;
        } catch (SQLException exception) {
            throw databaseFailure("修改密码失败", exception);
        }
    }

    private UserRow findUserForUpdate(Connection connection, String username)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(FIND_USER_SQL)) {
            statement.setString(1, username);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? mapUser(resultSet) : null;
            }
        }
    }

    private UserRow findUserForUpdateById(Connection connection, long userId)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT
                    id,
                    username,
                    password_hash,
                    display_name,
                    role,
                    is_active,
                    failed_login_attempts,
                    locked_until,
                    token_version
                FROM users
                WHERE id = ?
                  AND deleted_at IS NULL
                FOR UPDATE
                """)) {
            statement.setLong(1, userId);
            try (ResultSet resultSet = statement.executeQuery()) {
                return resultSet.next() ? mapUser(resultSet) : null;
            }
        }
    }

    private static UserRow mapUser(ResultSet resultSet) throws SQLException {
        return new UserRow(
                resultSet.getLong("id"),
                resultSet.getString("username"),
                resultSet.getString("password_hash"),
                resultSet.getString("display_name"),
                resultSet.getString("role"),
                resultSet.getBoolean("is_active"),
                resultSet.getInt("failed_login_attempts"),
                resultSet.getTimestamp("locked_until"),
                resultSet.getInt("token_version")
        );
    }

    private void updateLoginFailure(
            Connection connection,
            long userId,
            int failedAttempts,
            Timestamp lockedUntil
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(RECORD_LOGIN_FAILURE_SQL)) {
            statement.setInt(1, failedAttempts);
            statement.setTimestamp(2, lockedUntil);
            statement.setLong(3, userId);
            statement.executeUpdate();
        }
    }

    private void resetLoginFailures(
            Connection connection,
            long userId,
            Timestamp loginAt,
            String ipAddress
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(RESET_LOGIN_FAILURES_SQL)) {
            statement.setTimestamp(1, loginAt);
            statement.setString(2, ipAddress);
            statement.setLong(3, userId);
            statement.executeUpdate();
        }
    }

    private long insertSession(
            Connection connection,
            UserRow user,
            String sessionToken,
            String csrfToken,
            Timestamp expiresAt,
            Timestamp now,
            String ipAddress,
            String userAgent
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                INSERT_SESSION_SQL,
                Statement.RETURN_GENERATED_KEYS
        )) {
            statement.setLong(1, user.id());
            statement.setBytes(2, sha256(sessionToken));
            statement.setString(3, csrfToken);
            statement.setInt(4, user.tokenVersion());
            statement.setTimestamp(5, expiresAt);
            statement.setTimestamp(6, now);
            statement.setString(7, ipAddress);
            statement.setString(8, userAgent);
            statement.executeUpdate();
            try (ResultSet keys = statement.getGeneratedKeys()) {
                if (!keys.next()) {
                    throw new SQLException("后台会话编号生成失败");
                }
                return keys.getLong(1);
            }
        }
    }

    private void updateLastUsed(Connection connection, long sessionId, Timestamp now)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(
                "UPDATE admin_sessions SET last_used_at = ? WHERE id = ?")) {
            statement.setTimestamp(1, now);
            statement.setLong(2, sessionId);
            statement.executeUpdate();
        }
    }

    private void cleanupSecurityRecords(Connection connection, Timestamp now)
            throws SQLException {
        Timestamp sessionCutoff = Timestamp.from(
                now.toInstant().minus(SESSION_RETENTION)
        );
        Timestamp logCutoff = Timestamp.from(now.toInstant().minus(LOG_RETENTION));
        try (PreparedStatement statement = connection.prepareStatement("""
                DELETE FROM admin_sessions
                WHERE expires_at < ?
                   OR (revoked_at IS NOT NULL AND revoked_at < ?)
                ORDER BY id ASC
                LIMIT %d
                """.formatted(CLEANUP_BATCH_SIZE))) {
            statement.setTimestamp(1, sessionCutoff);
            statement.setTimestamp(2, sessionCutoff);
            statement.executeUpdate();
        }
        try (PreparedStatement statement = connection.prepareStatement("""
                DELETE FROM admin_logs
                WHERE created_at < ?
                ORDER BY id ASC
                LIMIT %d
                """.formatted(CLEANUP_BATCH_SIZE))) {
            statement.setTimestamp(1, logCutoff);
            statement.executeUpdate();
        }
    }

    private SessionOwner findSessionOwner(Connection connection, byte[] tokenHash)
            throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement("""
                SELECT s.id AS session_id, u.id AS user_id, u.username
                FROM admin_sessions s
                JOIN users u ON u.id = s.user_id
                WHERE s.token_hash = ?
                  AND s.revoked_at IS NULL
                """)) {
            statement.setBytes(1, tokenHash);
            try (ResultSet resultSet = statement.executeQuery()) {
                if (!resultSet.next()) {
                    return null;
                }
                return new SessionOwner(
                        resultSet.getLong("session_id"),
                        resultSet.getLong("user_id"),
                        resultSet.getString("username")
                );
            }
        }
    }

    private void insertLog(
            Connection connection,
            Long userId,
            String operatorUsername,
            String action,
            String entityType,
            Long entityId,
            String result,
            String summary,
            String ipAddress
    ) throws SQLException {
        try (PreparedStatement statement = connection.prepareStatement(INSERT_LOG_SQL)) {
            if (userId == null) {
                statement.setNull(1, java.sql.Types.BIGINT);
            } else {
                statement.setLong(1, userId);
            }
            statement.setString(2, operatorUsername);
            statement.setString(3, action);
            statement.setString(4, entityType);
            if (entityId == null) {
                statement.setNull(5, java.sql.Types.BIGINT);
            } else {
                statement.setLong(5, entityId);
            }
            statement.setString(6, result);
            statement.setString(7, summary);
            statement.setString(8, ipAddress);
            statement.executeUpdate();
        }
    }

    private String generateToken() {
        byte[] token = new byte[TOKEN_BYTES];
        secureRandom.nextBytes(token);
        return Base64.getUrlEncoder().withoutPadding().encodeToString(token);
    }

    private static byte[] hashSessionToken(String token) {
        if (token == null || token.length() != TOKEN_LENGTH) {
            return null;
        }
        try {
            byte[] encoded = token.getBytes(StandardCharsets.US_ASCII);
            if (Base64.getUrlDecoder().decode(encoded).length != TOKEN_BYTES) {
                return null;
            }
        } catch (IllegalArgumentException exception) {
            return null;
        }
        return sha256(token);
    }

    private static byte[] sha256(String value) {
        try {
            return MessageDigest.getInstance("SHA-256")
                    .digest(value.getBytes(StandardCharsets.UTF_8));
        } catch (NoSuchAlgorithmException exception) {
            throw new IllegalStateException("当前运行环境不支持 SHA-256", exception);
        }
    }

    private static String sanitizeIp(String value) {
        if (value == null) {
            return null;
        }
        String cleaned = value.codePoints()
                .filter(codePoint -> !Character.isISOControl(codePoint))
                .collect(
                        StringBuilder::new,
                        StringBuilder::appendCodePoint,
                        StringBuilder::append
                )
                .toString()
                .strip();
        if (cleaned.isEmpty()) {
            return null;
        }
        return cleaned.length() <= 45 ? cleaned : cleaned.substring(0, 45);
    }

    private static String sanitizeUserAgent(String value) {
        if (value == null) {
            return null;
        }
        String cleaned = value.codePoints()
                .filter(codePoint -> !Character.isISOControl(codePoint))
                .collect(
                        StringBuilder::new,
                        StringBuilder::appendCodePoint,
                        StringBuilder::append
                )
                .toString()
                .strip();
        if (cleaned.isEmpty()) {
            return null;
        }
        return cleaned.length() <= 255 ? cleaned : cleaned.substring(0, 255);
    }

    private static String safeOperatorUsername(String value) {
        if (value == null || value.isBlank()) {
            return "未知用户";
        }
        String cleaned = value.codePoints()
                .filter(codePoint -> !Character.isISOControl(codePoint))
                .collect(
                        StringBuilder::new,
                        StringBuilder::appendCodePoint,
                        StringBuilder::append
                )
                .toString()
                .strip();
        if (cleaned.isEmpty()) {
            return "未知用户";
        }
        return cleaned.length() <= MAX_USERNAME_LENGTH
                ? cleaned
                : cleaned.substring(0, MAX_USERNAME_LENGTH);
    }

    private static IllegalStateException databaseFailure(String message, SQLException cause) {
        LOGGER.error(
                "{}: {} [SQLState={}, errorCode={}, message={}]",
                message,
                cause.getClass().getSimpleName(),
                cause.getSQLState(),
                cause.getErrorCode(),
                cause.getMessage()
        );
        return new IllegalStateException(message, cause);
    }

    private record UserRow(
            long id,
            String username,
            String passwordHash,
            String displayName,
            String role,
            boolean active,
            int failedLoginAttempts,
            Timestamp lockedUntil,
            int tokenVersion
    ) {
    }

    private record SessionOwner(long sessionId, long userId, String username) {
    }
}
