package com.idolfinder.admin;

import java.util.Optional;

public interface AdminAuth {
    AdminLogin login(
            String username,
            String password,
            String ipAddress,
            String userAgent
    );

    Optional<AdminSession> authenticate(String sessionToken);

    void logout(String sessionToken, String ipAddress);

    void changePassword(
            AdminUser user,
            String currentPassword,
            String newPassword,
            String ipAddress
    );

    record AdminSession(
            long sessionId,
            AdminUser user,
            String csrfToken
    ) {
    }

    record AdminLogin(
            String sessionToken,
            AdminSession session
    ) {
    }
}
