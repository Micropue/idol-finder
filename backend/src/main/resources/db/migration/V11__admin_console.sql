-- Idol Finder 管理后台基础设施
-- 首页精选配置、数据库会话以及初始管理员账号。

CREATE TABLE `home_featured_movies` (
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '首页轮播作品 ID',
    `sort_order` TINYINT UNSIGNED NOT NULL COMMENT '轮播顺序，0 到 4',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`movie_id`),
    UNIQUE KEY `uq_home_featured_sort_order` (`sort_order`),
    CONSTRAINT `chk_home_featured_sort_order`
        CHECK (`sort_order` BETWEEN 0 AND 4),
    CONSTRAINT `fk_home_featured_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='首页五部轮播作品配置表';

INSERT INTO `home_featured_movies` (`movie_id`, `sort_order`)
SELECT `movie_id`, ROW_NUMBER() OVER (ORDER BY `movie_id`) - 1
FROM (
    SELECT `id` AS `movie_id`
    FROM `movies`
    WHERE `media_type` = 'MOVIE'
      AND `deleted_at` IS NULL
      AND `backdrop_url` IS NOT NULL
      AND TRIM(`backdrop_url`) <> ''
    ORDER BY `id`
    LIMIT 5
) AS `selected_movies`;

CREATE TABLE `admin_sessions` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '后台会话 ID',
    `user_id` BIGINT UNSIGNED NOT NULL COMMENT '后台用户 ID',
    `token_hash` VARBINARY(32) NOT NULL COMMENT '会话令牌 SHA-256 哈希',
    `csrf_token` CHAR(64) CHARACTER SET ascii COLLATE ascii_bin NOT NULL COMMENT 'CSRF 校验令牌',
    `token_version` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '签发时的用户令牌版本',
    `expires_at` DATETIME(3) NOT NULL COMMENT '过期时间',
    `last_used_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '最近使用时间',
    `revoked_at` DATETIME(3) NULL COMMENT '撤销时间，NULL 表示仍有效',
    `ip_address` VARCHAR(45) NULL COMMENT '登录来源 IP，兼容 IPv6',
    `user_agent` VARCHAR(255) NULL COMMENT '登录客户端标识',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_admin_sessions_token_hash` (`token_hash`),
    KEY `idx_admin_sessions_user_active` (`user_id`, `revoked_at`, `expires_at`),
    KEY `idx_admin_sessions_expires_at` (`expires_at`),
    CONSTRAINT `fk_admin_sessions_user`
        FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='后台登录会话表';

CREATE INDEX `idx_movies_admin_status_type_updated`
    ON `movies` (`deleted_at`, `media_type`, `updated_at`);
CREATE INDEX `idx_movies_admin_status_updated`
    ON `movies` (`deleted_at`, `updated_at`);
CREATE INDEX `idx_actors_admin_status_updated`
    ON `actors` (`deleted_at`, `updated_at`);

-- 初始管理员 root；仅保存 PBKDF2-HMAC-SHA256 哈希，不覆盖已有账号密码。
INSERT INTO `users` (
    `username`, `password_hash`, `display_name`, `role`, `is_active`
)
SELECT
    'root',
    'pbkdf2-sha256$600000$kPPRcLrB8CBMB0rh1c7mIA$LtLnBGruAuOaH3XR0DXTYD1mnE/lynTYIPbA06RqLRo',
    '超级管理员',
    'ADMIN',
    TRUE
WHERE NOT EXISTS (
    SELECT 1 FROM `users` WHERE `username` = 'root'
);
