-- Idol Finder 作品 Logo 与正版平台站内搜索渠道
-- 仅提供各平台官方站内搜索链接，不伪造具体影片播放页；标题内特殊字符经 SQL 百分号编码。

UPDATE `movies` SET `logo_url` = 'https://image.tmdb.org/t/p/original/4Hu4w5p0mwL2Wvyk3gqu2JRDGHl.png' WHERE `id` = 1;
UPDATE `movies` SET `logo_url` = 'https://image.tmdb.org/t/p/original/iXYh7y0vI1DZR0taTuvrr8PSnOd.png' WHERE `id` = 2;
UPDATE `movies` SET `logo_url` = 'https://image.tmdb.org/t/p/original/55Sgp2TMTiTXRVrRsySAT6wq1Ak.png' WHERE `id` = 3;
UPDATE `movies` SET `logo_url` = 'https://image.tmdb.org/t/p/original/e04vIz1m17rqcWXwbe7DEnzwbBy.png' WHERE `id` = 4;
UPDATE `movies` SET `logo_url` = 'https://image.tmdb.org/t/p/original/7Uqhv24pGJs4Ns31NoOPWFJGWNG.png' WHERE `id` = 5;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '爱奇艺', 'IQIYI', CONCAT('https://so.iqiyi.com/so/q_', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies` WHERE `media_type` IN ('MOVIE', 'TV_SERIES', 'VARIETY') AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '腾讯视频', 'TENCENT_VIDEO', CONCAT('https://v.qq.com/x/search/?q=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies` WHERE `media_type` IN ('MOVIE', 'TV_SERIES', 'VARIETY') AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '优酷', 'YOUKU', CONCAT('https://so.youku.com/search_video/q_', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies` WHERE `media_type` IN ('MOVIE', 'TV_SERIES', 'VARIETY') AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '芒果TV', 'MGTV', CONCAT('https://so.mgtv.com/so?k=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D')), 'SEARCH', '中国大陆'
FROM `movies` WHERE `media_type` IN ('MOVIE', 'TV_SERIES', 'VARIETY') AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, 'QQ音乐', 'QQ_MUSIC', CONCAT('https://y.qq.com/n/ryqq/search?w=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D'), '&t=song'), 'LISTEN', '中国大陆'
FROM `movies` WHERE `media_type` = 'MUSIC' AND `deleted_at` IS NULL;

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`)
SELECT `id`, '网易云音乐', 'NETEASE_MUSIC', CONCAT('https://music.163.com/#/search/m/?s=', REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(`title`, '%', '%25'), ' ', '%20'), '#', '%23'), '&', '%26'), '?', '%3F'), '/', '%2F'), '+', '%2B'), '=', '%3D'), '&type=1'), 'LISTEN', '中国大陆'
FROM `movies` WHERE `media_type` = 'MUSIC' AND `deleted_at` IS NULL;
