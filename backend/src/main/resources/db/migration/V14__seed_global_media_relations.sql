-- Idol Finder 全球影视作品观看入口
-- 仅提供正版平台与第三方片源站内搜索入口，标题内特殊字符经 SQL 百分号编码。

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '爱奇艺', 'IQIYI', CONCAT('https://so.iqiyi.com/so/q_', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies`
WHERE `id` BETWEEN 198 AND 1197
  AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '腾讯视频', 'TENCENT_VIDEO', CONCAT('https://v.qq.com/x/search/?q=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies`
WHERE `id` BETWEEN 198 AND 1197
  AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '优酷', 'YOUKU', CONCAT('https://so.youku.com/search_video/q_', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies`
WHERE `id` BETWEEN 198 AND 1197
  AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '芒果TV', 'MGTV', CONCAT('https://so.mgtv.com/so?k=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies`
WHERE `id` BETWEEN 198 AND 1197
  AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, 'Atlantic', 'ATLANTIC', CONCAT('https://atlantic.bz/search?q=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SOURCE_SEARCH', '全球'
FROM `movies`
WHERE `id` BETWEEN 198 AND 1197
  AND `deleted_at` IS NULL;
