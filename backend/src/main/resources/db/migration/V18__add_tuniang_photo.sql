-- 为“兔娘”（id 1857）补充真人肖像照片。
-- 来源：百度百科“兔娘”词条概述图（https://bkso.baidu.com/item/%E5%85%94%E5%A8%98/65682264）。
-- 该图为公开百科概述图，并非开放许可；版权归原作者或相关权利人所有。
-- 图床对跨站 Referer 返回 403，前端已配置 Referrer-Policy: same-origin 并加入图床白名单。

UPDATE `actors`
SET `photo_url` = 'https://bkimg.cdn.bcebos.com/pic/b64543a98226cffc1e17764a525d5d90f603728dbc8c'
WHERE `id` = 1857
  AND `name` = '兔娘'
  AND (`photo_url` IS NULL OR `photo_url` = '')
  AND `deleted_at` IS NULL;
