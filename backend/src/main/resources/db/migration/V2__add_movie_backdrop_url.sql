-- 为影视作品补充横版大图字段，竖版基础海报继续保存在 poster_url。

ALTER TABLE `movies`
    ADD COLUMN `backdrop_url` VARCHAR(2048) NULL
        COMMENT '横版大图或背景剧照地址'
        AFTER `poster_url`;
