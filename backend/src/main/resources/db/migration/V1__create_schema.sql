-- Idol Finder 初始数据库结构
-- 由 Flyway 在开发启动时自动校验迁移历史并执行未应用的迁移。

CREATE TABLE `movies` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '作品 ID',
    `title` VARCHAR(255) NOT NULL COMMENT '作品名称（主要展示名）',
    `original_title` VARCHAR(255) NULL COMMENT '原名或外文名',
    `media_type` VARCHAR(16) NOT NULL COMMENT '作品类型：MOVIE、TV_SERIES、OTHER',
    `poster_url` VARCHAR(2048) NULL COMMENT '海报地址',
    `synopsis` TEXT NULL COMMENT '剧情简介',
    `release_date` DATE NULL COMMENT '上映或首播日期',
    `country_region` VARCHAR(255) NULL COMMENT '国家或地区，多个值以顿号分隔',
    `language` VARCHAR(255) NULL COMMENT '语言，多个值以顿号分隔',
    `runtime_minutes` SMALLINT UNSIGNED NULL COMMENT '片长或单集时长（分钟）',
    `directors` VARCHAR(500) NULL COMMENT '导演，多个名字以顿号分隔',
    `writers` VARCHAR(500) NULL COMMENT '编剧，多个名字以顿号分隔',
    `production_companies` VARCHAR(500) NULL COMMENT '制片公司，多个名称以顿号分隔',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    `deleted_at` DATETIME(3) NULL COMMENT '逻辑删除时间，NULL 表示未删除',
    PRIMARY KEY (`id`),
    KEY `idx_movies_title` (`title`),
    KEY `idx_movies_original_title` (`original_title`),
    KEY `idx_movies_media_type` (`media_type`),
    KEY `idx_movies_release_date` (`release_date`),
    KEY `idx_movies_deleted_created` (`deleted_at`, `created_at`),
    KEY `idx_movies_updated_at` (`updated_at`),
    CONSTRAINT `chk_movies_media_type`
        CHECK (`media_type` IN ('MOVIE', 'TV_SERIES', 'OTHER')),
    CONSTRAINT `chk_movies_runtime`
        CHECK (`runtime_minutes` IS NULL OR `runtime_minutes` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品表';

CREATE TABLE `actors` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '演员 ID',
    `name` VARCHAR(150) NOT NULL COMMENT '演员姓名',
    `original_name` VARCHAR(200) NULL COMMENT '外文名或原名',
    `photo_url` VARCHAR(2048) NULL COMMENT '演员照片地址',
    `gender` VARCHAR(16) NULL COMMENT 'MALE、FEMALE、NON_BINARY、OTHER；仅在来源可靠且必要时填写',
    `birth_date` DATE NULL COMMENT '出生日期',
    `country_region` VARCHAR(100) NULL COMMENT '国籍或地区',
    `occupations` VARCHAR(255) NULL COMMENT '职业，多个值以顿号分隔',
    `biography` TEXT NULL COMMENT '个人简介',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    `deleted_at` DATETIME(3) NULL COMMENT '逻辑删除时间，NULL 表示未删除',
    PRIMARY KEY (`id`),
    KEY `idx_actors_name` (`name`),
    KEY `idx_actors_original_name` (`original_name`),
    KEY `idx_actors_deleted_created` (`deleted_at`, `created_at`),
    KEY `idx_actors_updated_at` (`updated_at`),
    CONSTRAINT `chk_actors_gender`
        CHECK (`gender` IS NULL OR `gender` IN ('MALE', 'FEMALE', 'NON_BINARY', 'OTHER'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='演员信息表';

CREATE TABLE `characters` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '角色 ID',
    `name` VARCHAR(150) NOT NULL COMMENT '角色名称',
    `image_url` VARCHAR(2048) NULL COMMENT '角色图片地址',
    `description` TEXT NULL COMMENT '角色简介',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    `deleted_at` DATETIME(3) NULL COMMENT '逻辑删除时间，NULL 表示未删除',
    PRIMARY KEY (`id`),
    KEY `idx_characters_name` (`name`),
    KEY `idx_characters_deleted_created` (`deleted_at`, `created_at`),
    KEY `idx_characters_updated_at` (`updated_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色信息表；所属作品通过 movie_characters 关联';

CREATE TABLE `movie_genres` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '影视类型 ID',
    `name` VARCHAR(60) NOT NULL COMMENT '类型名称',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    `deleted_at` DATETIME(3) NULL COMMENT '逻辑删除时间，NULL 表示未删除',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_genres_name` (`name`),
    KEY `idx_movie_genres_deleted_at` (`deleted_at`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视类型表';

CREATE TABLE `users` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '用户 ID',
    `username` VARCHAR(64) NOT NULL COMMENT '登录用户名',
    `password_hash` VARCHAR(255) NOT NULL COMMENT '密码哈希，禁止存储明文密码',
    `display_name` VARCHAR(100) NOT NULL COMMENT '显示名称',
    `role` VARCHAR(20) NOT NULL DEFAULT 'EDITOR' COMMENT '后台角色：ADMIN、EDITOR',
    `is_active` BOOLEAN NOT NULL DEFAULT TRUE COMMENT '是否启用',
    `failed_login_attempts` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '连续登录失败次数',
    `locked_until` DATETIME(3) NULL COMMENT '登录锁定截止时间',
    `last_login_at` DATETIME(3) NULL COMMENT '最后登录时间',
    `last_login_ip` VARCHAR(45) NULL COMMENT '最后登录 IP，兼容 IPv6',
    `token_version` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT 'JWT 版本号，递增后旧令牌失效',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    `deleted_at` DATETIME(3) NULL COMMENT '逻辑删除时间，NULL 表示未删除',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_users_username` (`username`),
    KEY `idx_users_active_role` (`is_active`, `role`),
    KEY `idx_users_deleted_at` (`deleted_at`),
    CONSTRAINT `chk_users_role`
        CHECK (`role` IN ('ADMIN', 'EDITOR'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='后台用户表';

CREATE TABLE `movie_aliases` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '影视别名 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '所属影视作品 ID',
    `alias` VARCHAR(255) NOT NULL COMMENT '别名内容',
    `alias_type` VARCHAR(20) NOT NULL DEFAULT 'ALIAS' COMMENT 'ALIAS、FOREIGN、STAGE、FORMER、NICKNAME、ALTERNATIVE、OTHER',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_aliases_movie_alias` (`movie_id`, `alias`),
    KEY `idx_movie_aliases_alias` (`alias`),
    CONSTRAINT `chk_movie_aliases_type`
        CHECK (`alias_type` IN ('ALIAS', 'FOREIGN', 'STAGE', 'FORMER', 'NICKNAME', 'ALTERNATIVE', 'OTHER')),
    CONSTRAINT `fk_movie_aliases_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品别名表';

CREATE TABLE `actor_aliases` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '演员别名 ID',
    `actor_id` BIGINT UNSIGNED NOT NULL COMMENT '所属演员 ID',
    `alias` VARCHAR(255) NOT NULL COMMENT '艺名、曾用名或其他别名',
    `alias_type` VARCHAR(20) NOT NULL DEFAULT 'ALIAS' COMMENT 'ALIAS、FOREIGN、STAGE、FORMER、NICKNAME、ALTERNATIVE、OTHER',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_actor_aliases_actor_alias` (`actor_id`, `alias`),
    KEY `idx_actor_aliases_alias` (`alias`),
    CONSTRAINT `chk_actor_aliases_type`
        CHECK (`alias_type` IN ('ALIAS', 'FOREIGN', 'STAGE', 'FORMER', 'NICKNAME', 'ALTERNATIVE', 'OTHER')),
    CONSTRAINT `fk_actor_aliases_actor`
        FOREIGN KEY (`actor_id`) REFERENCES `actors` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='演员别名表';

CREATE TABLE `character_aliases` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '角色别名 ID',
    `character_id` BIGINT UNSIGNED NOT NULL COMMENT '所属角色 ID',
    `alias` VARCHAR(255) NOT NULL COMMENT '别名、曾用名或其他称呼',
    `alias_type` VARCHAR(20) NOT NULL DEFAULT 'ALIAS' COMMENT 'ALIAS、FOREIGN、STAGE、FORMER、NICKNAME、ALTERNATIVE、OTHER',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_character_aliases_character_alias` (`character_id`, `alias`),
    KEY `idx_character_aliases_alias` (`alias`),
    CONSTRAINT `chk_character_aliases_type`
        CHECK (`alias_type` IN ('ALIAS', 'FOREIGN', 'STAGE', 'FORMER', 'NICKNAME', 'ALTERNATIVE', 'OTHER')),
    CONSTRAINT `fk_character_aliases_character`
        FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='角色别名表';

CREATE TABLE `movie_actors` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '作品演员关联 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '影视作品 ID',
    `actor_id` BIGINT UNSIGNED NOT NULL COMMENT '演员 ID',
    `billing_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '演员阵容排序，值越小越靠前',
    `is_representative` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '是否属于该演员的代表作品',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_actors_movie_actor` (`movie_id`, `actor_id`),
    KEY `idx_movie_actors_movie_order` (`movie_id`, `billing_order`),
    KEY `idx_movie_actors_actor_representative` (`actor_id`, `is_representative`),
    CONSTRAINT `fk_movie_actors_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_movie_actors_actor`
        FOREIGN KEY (`actor_id`) REFERENCES `actors` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品与演员关联表';

CREATE TABLE `movie_characters` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '作品角色关联 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '所属影视作品 ID',
    `character_id` BIGINT UNSIGNED NOT NULL COMMENT '角色 ID',
    `is_main` BOOLEAN NOT NULL DEFAULT FALSE COMMENT '是否为主要角色',
    `sort_order` SMALLINT UNSIGNED NOT NULL DEFAULT 0 COMMENT '角色展示顺序，值越小越靠前',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_characters_movie_character` (`movie_id`, `character_id`),
    UNIQUE KEY `uq_movie_characters_character` (`character_id`),
    KEY `idx_movie_characters_movie_order` (`movie_id`, `sort_order`),
    CONSTRAINT `fk_movie_characters_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_movie_characters_character`
        FOREIGN KEY (`character_id`) REFERENCES `characters` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品与角色关联表；每个角色只属于一部作品';

CREATE TABLE `actor_characters` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '演员角色关联 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '所属影视作品 ID，用于保证演员、角色与作品一致',
    `actor_id` BIGINT UNSIGNED NOT NULL COMMENT '饰演演员 ID',
    `character_id` BIGINT UNSIGNED NOT NULL COMMENT '被饰演角色 ID',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_actor_characters_movie_actor_character` (`movie_id`, `actor_id`, `character_id`),
    KEY `idx_actor_characters_movie_character` (`movie_id`, `character_id`),
    KEY `idx_actor_characters_actor_movie` (`actor_id`, `movie_id`),
    KEY `idx_actor_characters_character_movie` (`character_id`, `movie_id`),
    CONSTRAINT `fk_actor_characters_movie_actor`
        FOREIGN KEY (`movie_id`, `actor_id`) REFERENCES `movie_actors` (`movie_id`, `actor_id`) ON DELETE CASCADE,
    CONSTRAINT `fk_actor_characters_movie_character`
        FOREIGN KEY (`movie_id`, `character_id`) REFERENCES `movie_characters` (`movie_id`, `character_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='演员与角色关联表；支持同一角色由多位演员饰演';

CREATE TABLE `movie_genre_relations` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '作品类型关联 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '影视作品 ID',
    `genre_id` BIGINT UNSIGNED NOT NULL COMMENT '影视类型 ID',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_genre_relations_movie_genre` (`movie_id`, `genre_id`),
    KEY `idx_movie_genre_relations_genre` (`genre_id`),
    CONSTRAINT `fk_movie_genre_relations_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_movie_genre_relations_genre`
        FOREIGN KEY (`genre_id`) REFERENCES `movie_genres` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品与类型关联表';

CREATE TABLE `viewing_sources` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '观看渠道 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '影视作品 ID',
    `platform_name` VARCHAR(100) NOT NULL COMMENT '合法视频平台名称',
    `watch_url` VARCHAR(2048) NOT NULL COMMENT '合法观看入口地址',
    `resource_type` VARCHAR(16) NOT NULL COMMENT 'STREAM（在线播放）、RENT（租赁）、BUY（购买）',
    `region` VARCHAR(100) NOT NULL COMMENT '适用国家或地区',
    `data_updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '渠道数据最后更新时间',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    `deleted_at` DATETIME(3) NULL COMMENT '逻辑删除时间，NULL 表示当前可用',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_viewing_sources_offer` (`movie_id`, `platform_name`, `resource_type`, `region`),
    KEY `idx_viewing_sources_platform` (`platform_name`),
    KEY `idx_viewing_sources_deleted_at` (`deleted_at`),
    CONSTRAINT `chk_viewing_sources_type`
        CHECK (`resource_type` IN ('STREAM', 'RENT', 'BUY')),
    CONSTRAINT `fk_viewing_sources_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品合法观看渠道表';

CREATE TABLE `movie_relations` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '影视作品关系 ID',
    `source_movie_id` BIGINT UNSIGNED NOT NULL COMMENT '当前影视作品 ID',
    `target_movie_id` BIGINT UNSIGNED NOT NULL COMMENT '关联影视作品 ID',
    `relation_type` VARCHAR(20) NOT NULL DEFAULT 'RELATED' COMMENT 'SAME_SERIES（同系列）、RELATED（相关作品）',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_relations_pair` (`source_movie_id`, `target_movie_id`, `relation_type`),
    KEY `idx_movie_relations_target` (`target_movie_id`, `relation_type`),
    CONSTRAINT `chk_movie_relations_type`
        CHECK (`relation_type` IN ('SAME_SERIES', 'RELATED')),
    CONSTRAINT `chk_movie_relations_not_self`
        CHECK (`source_movie_id` <> `target_movie_id`),
    CONSTRAINT `fk_movie_relations_source`
        FOREIGN KEY (`source_movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE,
    CONSTRAINT `fk_movie_relations_target`
        FOREIGN KEY (`target_movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品同系列及相关关系表';

CREATE TABLE `movie_ratings` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '第三方评分 ID',
    `movie_id` BIGINT UNSIGNED NOT NULL COMMENT '影视作品 ID',
    `source_name` VARCHAR(64) NOT NULL COMMENT '评分来源名称，如豆瓣、IMDb',
    `score` DECIMAL(5,2) NOT NULL COMMENT '评分值',
    `max_score` DECIMAL(5,2) NOT NULL DEFAULT 10.00 COMMENT '评分满分刻度，如 10.00 或 100.00',
    `rating_count` INT UNSIGNED NULL COMMENT '评分人数',
    `source_url` VARCHAR(2048) NULL COMMENT '评分来源页面地址',
    `authorization_note` VARCHAR(500) NULL COMMENT '数据来源及授权情况说明',
    `fetched_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '评分数据采集或更新时间',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    UNIQUE KEY `uq_movie_ratings_movie_source` (`movie_id`, `source_name`),
    KEY `idx_movie_ratings_source` (`source_name`),
    CONSTRAINT `chk_movie_ratings_score`
        CHECK (`max_score` > 0 AND `score` >= 0 AND `score` <= `max_score`),
    CONSTRAINT `fk_movie_ratings_movie`
        FOREIGN KEY (`movie_id`) REFERENCES `movies` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='影视作品第三方评分表';

CREATE TABLE `admin_logs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '后台日志 ID',
    `user_id` BIGINT UNSIGNED NULL COMMENT '操作人 ID；账号被物理删除或登录用户不存在时为空',
    `operator_username` VARCHAR(64) NOT NULL COMMENT '操作时的用户名快照',
    `action` VARCHAR(32) NOT NULL COMMENT 'LOGIN、LOGOUT、CREATE、UPDATE、DELETE、LINK、UNLINK 等',
    `entity_type` VARCHAR(32) NOT NULL COMMENT 'MOVIE、ACTOR、CHARACTER、USER、AUTH 等',
    `entity_id` BIGINT UNSIGNED NULL COMMENT '关联业务记录 ID；登录等操作可为空',
    `result` VARCHAR(16) NOT NULL DEFAULT 'SUCCESS' COMMENT '操作结果：SUCCESS、FAILURE',
    `summary` VARCHAR(500) NULL COMMENT '操作摘要',
    `detail` JSON NULL COMMENT '变更前后内容等结构化详情，禁止记录密码和令牌',
    `ip_address` VARCHAR(45) NULL COMMENT '操作来源 IP，兼容 IPv6',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_admin_logs_user_created` (`user_id`, `created_at`),
    KEY `idx_admin_logs_entity_created` (`entity_type`, `entity_id`, `created_at`),
    KEY `idx_admin_logs_action_created` (`action`, `created_at`),
    KEY `idx_admin_logs_created` (`created_at`),
    CONSTRAINT `chk_admin_logs_result`
        CHECK (`result` IN ('SUCCESS', 'FAILURE')),
    CONSTRAINT `fk_admin_logs_user`
        FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='后台操作日志表';

CREATE TABLE `search_logs` (
    `id` BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '搜索记录 ID',
    `user_id` BIGINT UNSIGNED NULL COMMENT '搜索用户 ID；匿名搜索时为空',
    `visitor_key` VARCHAR(64) NULL COMMENT '匿名访客或会话标识，用于关联搜索历史，不存明文 IP',
    `keyword` VARCHAR(255) NOT NULL COMMENT '去除首尾空白后的搜索关键词',
    `search_scope` VARCHAR(16) NOT NULL DEFAULT 'ALL' COMMENT '搜索范围：ALL、MOVIE、ACTOR、CHARACTER',
    `result_count` INT UNSIGNED NOT NULL DEFAULT 0 COMMENT '本次搜索结果数',
    `created_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) COMMENT '创建时间',
    `updated_at` DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3) COMMENT '更新时间',
    PRIMARY KEY (`id`),
    KEY `idx_search_logs_created` (`created_at`),
    KEY `idx_search_logs_keyword_created` (`keyword`, `created_at`),
    KEY `idx_search_logs_user_created` (`user_id`, `created_at`),
    KEY `idx_search_logs_visitor_created` (`visitor_key`, `created_at`),
    KEY `idx_search_logs_scope_created` (`search_scope`, `created_at`),
    CONSTRAINT `chk_search_logs_scope`
        CHECK (`search_scope` IN ('ALL', 'MOVIE', 'ACTOR', 'CHARACTER')),
    CONSTRAINT `fk_search_logs_user`
        FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci COMMENT='搜索记录表';
