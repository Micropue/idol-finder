-- Idol Finder Atlantic 第三方片源搜索入口
-- Atlantic 不是官方播放平台，使用独立的 SOURCE_SEARCH 类型；标题内特殊字符经 SQL 百分号编码。

ALTER TABLE `viewing_sources`
    DROP CHECK `chk_viewing_sources_type`,
    ADD CONSTRAINT `chk_viewing_sources_type`
        CHECK (`resource_type` IN ('STREAM', 'RENT', 'BUY', 'SEARCH', 'LISTEN', 'SOURCE_SEARCH'));

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, 'Atlantic', 'ATLANTIC', CONCAT('https://atlantic.bz/search?q=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SOURCE_SEARCH', '全球'
FROM `movies`
WHERE `media_type` IN ('MOVIE', 'TV_SERIES', 'VARIETY')
  AND `deleted_at` IS NULL;
