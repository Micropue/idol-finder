-- Idol Finder 《复仇者联盟5：毁灭之日》真实资料
-- 来源：TMDB 电影详情页与图片库；采集日期 2026-12-23。
-- 中国大陆上映日期为 2026-12-16，北美为 2026-12-18；片长、演职员与角色取自 TMDB 当前资料。

INSERT INTO `movies` (
    `id`, `title`, `original_title`, `media_type`, `poster_url`, `backdrop_url`, `logo_url`,
    `synopsis`, `release_date`, `country_region`, `language`, `runtime_minutes`,
    `directors`, `writers`, `production_companies`, `duration_seconds`, `album_name`
) VALUES (
    196,
    '复仇者联盟5：毁灭之日',
    'Avengers: Doomsday',
    'MOVIE',
    'https://image.tmdb.org/t/p/w500/3DSrNTHvf7Kiaz6yCqx1665pm9T.jpg',
    'https://image.tmdb.org/t/p/original/tXNt66khUBZcusc22INKCeGRr4l.jpg',
    'https://image.tmdb.org/t/p/original/ggTGX5lMwzoSbm2WmlAFBK0EQdO.png',
    '来自三个截然不同宇宙、深受喜爱的英雄们，被命运推向一场生死对决，并共同面对前所未见、足以威胁万物存亡的终极危机。漫威电影宇宙的多重宇宙传奇将由此翻开全新篇章。',
    '2026-12-16',
    '美国',
    '英语',
    152,
    '安东尼·罗素、乔·罗素',
    '斯蒂芬·麦克菲利、迈克尔·沃尔德伦',
    '漫威影业、AGBO、华特迪士尼工作室电影',
    NULL,
    NULL
);

INSERT INTO `movie_aliases` (`movie_id`, `alias`, `alias_type`) VALUES
    (196, '复仇者联盟5', 'ALIAS'),
    (196, '复仇者联盟5：毁灭日', 'ALTERNATIVE'),
    (196, '复联5', 'NICKNAME'),
    (196, 'Avengers: Doomsday', 'FOREIGN'),
    (196, 'Avengers 5', 'ALTERNATIVE'),
    (196, 'Avengers: The Kang Dynasty', 'FORMER');

INSERT INTO `movie_genre_relations` (`movie_id`, `genre_id`) VALUES
    (196, 10),
    (196, 2),
    (196, 3);

INSERT INTO `actors` (
    `id`, `name`, `original_name`, `photo_url`, `gender`, `birth_date`, `country_region`, `occupations`
) VALUES
    (741, '佩德罗·帕斯卡', 'Pedro Pascal', 'https://image.tmdb.org/t/p/w300/oKcMbVn0NJTNzQt0ClKKvVXkm60.jpg', 'MALE', '1975-04-02', '智利、美国', '演员'),
    (742, '保罗·路德', 'Paul Rudd', 'https://image.tmdb.org/t/p/w300/6jtwNOLKy0LdsRAKwZqgYMAfd5n.jpg', 'MALE', '1969-04-06', '美国', '演员、编剧'),
    (743, '安东尼·麦凯', 'Anthony Mackie', 'https://image.tmdb.org/t/p/w300/vecvTm7SimizluJkyIwBxeLbvRm.jpg', 'MALE', '1978-09-23', '美国', '演员'),
    (744, '弗洛伦丝·皮尤', 'Florence Pugh', 'https://image.tmdb.org/t/p/w300/qqDsryavx9rwSMhDAxW6OC7oNQg.jpg', 'FEMALE', '1996-01-03', '英国', '演员'),
    (745, '凡妮莎·柯比', 'Vanessa Kirby', 'https://image.tmdb.org/t/p/w300/a8a9U00KL2JJkkekzhNnueIGKKF.jpg', 'FEMALE', '1988-04-18', '英国', '演员'),
    (746, '爱波·莫斯-巴克拉赫', 'Ebon Moss-Bachrach', 'https://image.tmdb.org/t/p/w300/bpynXAyo75U5c3nkPHAEGv37OXK.jpg', 'MALE', '1977-03-19', '美国', '演员');

INSERT INTO `actor_aliases` (`actor_id`, `alias`, `alias_type`) VALUES
    (741, 'Pedro Pascal', 'FOREIGN'),
    (741, '佩德羅·帕斯卡', 'ALIAS'),
    (742, 'Paul Rudd', 'FOREIGN'),
    (742, 'Paul Stephen Rudd', 'FOREIGN'),
    (742, '保羅·路德', 'ALIAS'),
    (743, 'Anthony Mackie', 'FOREIGN'),
    (743, '安東尼·麥凱', 'ALIAS'),
    (744, 'Florence Pugh', 'FOREIGN'),
    (744, '弗洛伦斯·皮尤', 'ALTERNATIVE'),
    (744, '弗洛倫絲·皮尤', 'ALIAS'),
    (745, 'Vanessa Kirby', 'FOREIGN'),
    (745, '凡妮莎•柯比', 'ALTERNATIVE'),
    (746, 'Ebon Moss-Bachrach', 'FOREIGN'),
    (746, '艾邦·摩斯-巴克拉赫', 'ALTERNATIVE');

INSERT INTO `characters` (`id`, `name`, `image_url`, `description`) VALUES
    (958, '维克托·冯·杜姆 / 毁灭博士', NULL, NULL),
    (959, '史蒂夫·罗杰斯 / 美国队长', NULL, NULL),
    (960, '雷神索尔', NULL, NULL),
    (961, '里德·理查兹 / 神奇先生', NULL, NULL),
    (962, '斯科特·朗 / 蚁人', NULL, NULL),
    (963, '山姆·威尔逊 / 美国队长', NULL, NULL),
    (964, '叶莲娜·贝洛娃', NULL, NULL),
    (965, '苏·斯托姆 / 隐形女侠', NULL, NULL),
    (966, '本·格林姆 / 石头人', NULL, NULL);

INSERT INTO `character_aliases` (`character_id`, `alias`, `alias_type`) VALUES
    (958, 'Victor von Doom', 'FOREIGN'),
    (958, 'Doctor Doom', 'FOREIGN'),
    (958, '毁灭博士', 'ALIAS'),
    (958, '末日博士', 'ALTERNATIVE'),
    (959, 'Steve Rogers', 'FOREIGN'),
    (959, 'Captain America', 'FOREIGN'),
    (960, 'Thor', 'FOREIGN'),
    (960, '索尔', 'ALIAS'),
    (961, 'Reed Richards', 'FOREIGN'),
    (961, 'Mister Fantastic', 'FOREIGN'),
    (961, 'Mr. Fantastic', 'FOREIGN'),
    (961, '神奇先生', 'ALIAS'),
    (962, 'Scott Lang', 'FOREIGN'),
    (962, 'Ant-Man', 'FOREIGN'),
    (962, '蚁人', 'ALIAS'),
    (963, 'Sam Wilson', 'FOREIGN'),
    (963, 'Captain America', 'FOREIGN'),
    (963, '猎鹰', 'ALTERNATIVE'),
    (964, 'Yelena Belova', 'FOREIGN'),
    (964, 'Yelena', 'FOREIGN'),
    (965, 'Sue Storm', 'FOREIGN'),
    (965, 'Invisible Woman', 'FOREIGN'),
    (965, 'Susan Storm', 'FOREIGN'),
    (965, '隐形女侠', 'ALIAS'),
    (966, 'Ben Grimm', 'FOREIGN'),
    (966, 'The Thing', 'FOREIGN'),
    (966, '石头人', 'ALIAS');

INSERT INTO `movie_actors` (`movie_id`, `actor_id`, `billing_order`, `is_representative`) VALUES
    (196, 7, 0, TRUE),
    (196, 10, 1, TRUE),
    (196, 13, 2, TRUE),
    (196, 741, 3, TRUE),
    (196, 742, 4, TRUE),
    (196, 743, 5, TRUE),
    (196, 744, 6, FALSE),
    (196, 745, 7, FALSE),
    (196, 746, 8, FALSE);

INSERT INTO `movie_characters` (`movie_id`, `character_id`, `is_main`, `sort_order`) VALUES
    (196, 958, TRUE, 0),
    (196, 959, TRUE, 1),
    (196, 960, TRUE, 2),
    (196, 961, TRUE, 3),
    (196, 962, TRUE, 4),
    (196, 963, TRUE, 5),
    (196, 964, FALSE, 6),
    (196, 965, FALSE, 7),
    (196, 966, FALSE, 8);

INSERT INTO `actor_characters` (`movie_id`, `actor_id`, `character_id`) VALUES
    (196, 7, 958),
    (196, 10, 959),
    (196, 13, 960),
    (196, 741, 961),
    (196, 742, 962),
    (196, 743, 963),
    (196, 744, 964),
    (196, 745, 965),
    (196, 746, 966);

INSERT INTO `viewing_sources` (`movie_id`, `platform_name`, `platform_code`, `watch_url`, `resource_type`, `region`) VALUES
    (196, '爱奇艺', 'IQIYI', 'https://so.iqiyi.com/so/q_复仇者联盟5：毁灭之日', 'SEARCH', '中国大陆'),
    (196, '腾讯视频', 'TENCENT_VIDEO', 'https://v.qq.com/x/search/?q=复仇者联盟5：毁灭之日', 'SEARCH', '中国大陆'),
    (196, '优酷', 'YOUKU', 'https://so.youku.com/search_video/q_复仇者联盟5：毁灭之日', 'SEARCH', '中国大陆'),
    (196, '芒果TV', 'MGTV', 'https://so.mgtv.com/so?k=复仇者联盟5：毁灭之日', 'SEARCH', '中国大陆'),
    (196, 'Atlantic', 'ATLANTIC', 'https://atlantic.bz/search?q=复仇者联盟5：毁灭之日', 'SOURCE_SEARCH', '全球');
