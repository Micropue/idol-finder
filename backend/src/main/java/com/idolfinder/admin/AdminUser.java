package com.idolfinder.admin;

public record AdminUser(
        long id,
        String username,
        String displayName,
        String role
) {
}
