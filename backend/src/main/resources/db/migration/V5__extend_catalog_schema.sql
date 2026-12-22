-- Idol Finder 目录扩展
-- 支持综艺、音乐作品、作品 Logo、角色中文别名以及官方平台搜索渠道。

ALTER TABLE `movies`
    DROP CHECK `chk_movies_media_type`,
    ADD COLUMN `logo_url` VARCHAR(2048) NULL COMMENT '透明作品 Logo 地址' AFTER `backdrop_url`,
    ADD COLUMN `duration_seconds` INT UNSIGNED NULL COMMENT '歌曲或音频时长（秒）' AFTER `runtime_minutes`,
    ADD COLUMN `album_name` VARCHAR(255) NULL COMMENT '歌曲所属专辑或单曲名称' AFTER `production_companies`,
    ADD CONSTRAINT `chk_movies_media_type`
        CHECK (`media_type` IN ('MOVIE', 'TV_SERIES', 'VARIETY', 'MUSIC', 'OTHER')),
    ADD CONSTRAINT `chk_movies_duration_seconds`
        CHECK (`duration_seconds` IS NULL OR `duration_seconds` > 0);

ALTER TABLE `viewing_sources`
    ADD COLUMN `platform_code` VARCHAR(32) NOT NULL DEFAULT 'UNKNOWN' COMMENT '稳定平台代码，如 IQIYI、TENCENT_VIDEO' AFTER `platform_name`,
    DROP CHECK `chk_viewing_sources_type`,
    ADD CONSTRAINT `chk_viewing_sources_type`
        CHECK (`resource_type` IN ('STREAM', 'RENT', 'BUY', 'SEARCH', 'LISTEN')),
    ADD KEY `idx_viewing_sources_platform_code` (`platform_code`);

ALTER TABLE `movie_characters`
    DROP INDEX `uq_movie_characters_character`,
    ADD KEY `idx_movie_characters_character` (`character_id`);
