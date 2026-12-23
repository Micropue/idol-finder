-- Idol Finder 原有演员资料补全
-- 仅在字段为空时回填 Wikidata 可核验的出生/去世日期、性别、国家地区、职业、简介与图片，不覆盖已有资料。

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-11-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、电影导演和摄影师。')
WHERE `id` = 1;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-01-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 2;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1963-12-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員和電影製片人。')
WHERE `id` = 3;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1939-05-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國男演員。')
WHERE `id` = 4;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-11-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '马克·鲁法洛（Mark Ruffalo）是来自美国的男艺人，职业包括电影演员、电影导演、电影制片人、编剧，出生于1967 年 11 月 22 日。英文资料简介：American actor (born 1967)。')
WHERE `id` = 5;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1937-06-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員、電影導演。')
WHERE `id` = 6;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-04-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Robert Downey Jr.，美國男演員。')
WHERE `id` = 7;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1933-03-14'),
    `death_date` = COALESCE(`death_date`, '2026-12-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國男演員（1933–2026）。')
WHERE `id` = 8;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1958-10-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、丹麦王国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 9;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-06-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '克里斯·埃文斯（Chris Evans）是来自美国的男艺人，职业包括演员、电影导演、电影制片人、配音员，出生于1981 年 6 月 13 日。英文资料简介：American actor (born 1981)。')
WHERE `id` = 10;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-02-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '演員，導演，製片人。')
WHERE `id` = 11;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1956-07-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、希腊'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 12;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-08-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '澳大利亚男演员（1983—）。')
WHERE `id` = 13;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1948-12-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加蓬、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員（Samuel L. Jackson）。')
WHERE `id` = 14;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1956-10-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '德国、美国、奥地利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '德籍奧地利演員。')
WHERE `id` = 15;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-01-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國男演員。')
WHERE `id` = 16;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1984-11-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 17;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-11-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '电影演员。')
WHERE `id` = 18;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-02-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員。')
WHERE `id` = 19;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-08-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 20;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-11-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 21;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-02-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、导演、制片人和作家。')
WHERE `id` = 22;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1951-09-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、电影监制。')
WHERE `id` = 23;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1958-10-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 24;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-04-04'),
    `death_date` = COALESCE(`death_date`, '2008-01-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '澳大利亞男演員。')
WHERE `id` = 25;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1954-02-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1954)。')
WHERE `id` = 26;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-04-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员。')
WHERE `id` = 27;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1942-07-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員。')
WHERE `id` = 28;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-10-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男演員。')
WHERE `id` = 29;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-09-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大男演員、導演、製片人和音樂家（Keanu Reeves）。')
WHERE `id` = 30;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Robert De Niro'),
    `birth_date` = COALESCE(`birth_date`, '1943-08-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '罗伯特·德尼罗（Robert De Niro）是美國男演員，出生于1943 年 8 月 17 日。')
WHERE `id` = 31;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Charlie Chaplin'),
    `birth_date` = COALESCE(`birth_date`, '1889-04-16'),
    `death_date` = COALESCE(`death_date`, '1977-12-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、大不列颠及爱尔兰联合王国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国喜剧演员 (1889–1977)。')
WHERE `id` = 32;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-03-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Australian actress。')
WHERE `id` = 34;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1984-09-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利演员。')
WHERE `id` = 35;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jessica Chastain'),
    `birth_date` = COALESCE(`birth_date`, '1977-03-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 36;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Gary Oldman'),
    `birth_date` = COALESCE(`birth_date`, '1958-03-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國男演員。')
WHERE `id` = 37;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Laurence Fishburne'),
    `birth_date` = COALESCE(`birth_date`, '1961-07-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 38;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Hugo Weaving'),
    `birth_date` = COALESCE(`birth_date`, '1960-04-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English actor (born 1960)。')
WHERE `id` = 39;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ben Kingsley'),
    `birth_date` = COALESCE(`birth_date`, '1943-12-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员。')
WHERE `id` = 40;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Robert Duvall'),
    `birth_date` = COALESCE(`birth_date`, '1931-01-05'),
    `death_date` = COALESCE(`death_date`, '2026-02-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 41;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Al Pacino'),
    `birth_date` = COALESCE(`birth_date`, '1940-04-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國電影和舞台演員兼導演。')
WHERE `id` = 42;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Marlon Brando'),
    `birth_date` = COALESCE(`birth_date`, '1924-04-03'),
    `death_date` = COALESCE(`death_date`, '2004-07-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员（Marlon Brando，1924—2004）。')
WHERE `id` = 43;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Diane Keaton'),
    `birth_date` = COALESCE(`birth_date`, '1946-01-05'),
    `death_date` = COALESCE(`death_date`, '2025-10-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress and film director (1946–2025)。')
WHERE `id` = 44;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Carrie Fisher'),
    `birth_date` = COALESCE(`birth_date`, '1956-10-21'),
    `death_date` = COALESCE(`death_date`, '2016-12-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress, writer and screenwriter (1956–2016)。')
WHERE `id` = 45;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1946-02-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English actor and mime artist (born 1946)。')
WHERE `id` = 46;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1963-12-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1963)。')
WHERE `id` = 47;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1910-05-23'),
    `death_date` = COALESCE(`death_date`, '1986-11-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American entertainer (1910–1986)。')
WHERE `id` = 48;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jack Nicholson'),
    `birth_date` = COALESCE(`birth_date`, '1937-04-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 49;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-02-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男演员、声优、歌手。')
WHERE `id` = 50;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1950-12-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '我修院达也是来自日本的男艺人，职业包括演员、歌手、音乐制作人、作曲家，出生于1950 年 12 月 10 日。英文资料简介：Japanese actor, seiyū and singer。')
WHERE `id` = 51;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-05-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男演員。')
WHERE `id` = 52;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-03-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員。')
WHERE `id` = 53;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-05-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '杰克·约翰逊是来自美国的男艺人，职业包括演员、电视演员、电影演员、配音员，出生于1978 年 5 月 28 日。英文资料简介：American actor。')
WHERE `id` = 54;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1995-05-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国的演员。')
WHERE `id` = 55;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Hailee Steinfeld'),
    `birth_date` = COALESCE(`birth_date`, '1996-12-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress and singer (born 1996)。')
WHERE `id` = 56;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Mahershala Ali'),
    `birth_date` = COALESCE(`birth_date`, '1974-02-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 57;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'J. K. Simmons'),
    `birth_date` = COALESCE(`birth_date`, '1955-01-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1955)。')
WHERE `id` = 58;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Miles Teller'),
    `birth_date` = COALESCE(`birth_date`, '1987-02-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 59;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Joe Pesci'),
    `birth_date` = COALESCE(`birth_date`, '1943-02-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员（1943年出生）。')
WHERE `id` = 60;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1992-03-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女性配音員（1992-）。')
WHERE `id` = 61;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1919-11-04'),
    `death_date` = COALESCE(`death_date`, '1996-02-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1919–1996)。')
WHERE `id` = 62;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-01-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '巴西的演员。')
WHERE `id` = 63;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jon Bernthal'),
    `birth_date` = COALESCE(`birth_date`, '1976-09-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1976)。')
WHERE `id` = 64;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'James Stewart'),
    `birth_date` = COALESCE(`birth_date`, '1908-05-20'),
    `death_date` = COALESCE(`death_date`, '1997-07-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '詹姆斯·斯图尔特（James Stewart）是美国演员（1908－1997），出生于1908 年 5 月 20 日，于1997 年 7 月 2 日去世。')
WHERE `id` = 65;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Joan Cusack'),
    `birth_date` = COALESCE(`birth_date`, '1962-10-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 66;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-05-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '早见沙织是日本女性配音員，出生于1991 年 5 月 29 日。')
WHERE `id` = 67;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-04-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '下野纮是日本男性配音員，出生于1980 年 4 月 21 日。')
WHERE `id` = 68;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-06-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '樱井孝宏是日本男性配音員，出生于1974 年 6 月 13 日。')
WHERE `id` = 69;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-06-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '花江夏树是日本男性配音員，出生于1991 年 6 月 26 日。')
WHERE `id` = 70;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Takashi Shimura'),
    `birth_date` = COALESCE(`birth_date`, '1905-03-12'),
    `death_date` = COALESCE(`death_date`, '1982-02-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '志村乔（Takashi Shimura）是来自日本的男艺人，职业包括电影演员、演员、舞台演员、电视演员，出生于1905 年 3 月 12 日，于1982 年 2 月 11 日去世。英文资料简介：Japanese actor (1905–1982)。')
WHERE `id` = 71;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1887-05-28'),
    `death_date` = COALESCE(`death_date`, '1971-11-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1887-1971)。')
WHERE `id` = 72;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Paulette Goddard'),
    `birth_date` = COALESCE(`birth_date`, '1910-06-03'),
    `death_date` = COALESCE(`death_date`, '1990-04-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国电影女演员（1910－1990）。')
WHERE `id` = 73;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1894-03-05'),
    `death_date` = COALESCE(`death_date`, '1963-10-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English actor (1894-1963)。')
WHERE `id` = 74;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1956-10-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '辻亲八是来自日本的男艺人，职业包括演员，出生于1956 年 10 月 20 日。英文资料简介：Japanese voice actor。')
WHERE `id` = 75;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-03-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '林原惠美是日本女性配音員、歌手、廣播主持人、作詞家，出生于1967 年 3 月 30 日。')
WHERE `id` = 76;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1984-09-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '波兰'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Agnes Albright是波蘭女演員，出生于1984 年 9 月 11 日。')
WHERE `id` = 77;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-12-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese voice actress。')
WHERE `id` = 78;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-12-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '宫村优子是来自日本的女艺人，职业包括演员、歌手、电台主持、配音演员，出生于1972 年 12 月 4 日。英文资料简介：Japanese voice actress, actress and singer。')
WHERE `id` = 79;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-06-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '绪方惠美是日本聲優、歌手，出生于1965 年 6 月 6 日。')
WHERE `id` = 80;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '诺伊·埃尔南德斯是墨西哥演員。')
WHERE `id` = 82;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Vittorio Gassman'),
    `birth_date` = COALESCE(`birth_date`, '1922-09-01'),
    `death_date` = COALESCE(`death_date`, '2000-06-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (1922–2000)。')
WHERE `id` = 83;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Casey Affleck'),
    `birth_date` = COALESCE(`birth_date`, '1975-08-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '演员。')
WHERE `id` = 84;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-05-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 85;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-09-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 86;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Tom Hardy'),
    `birth_date` = COALESCE(`birth_date`, '1977-09-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '汤姆·哈迪（Tom Hardy）是英国男演员，出生于1977 年 9 月 15 日。')
WHERE `id` = 87;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Elliot Page'),
    `birth_date` = COALESCE(`birth_date`, '1987-02-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'NON_BINARY'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大演员。')
WHERE `id` = 88;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1973-07-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 89;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Maggie Gyllenhaal'),
    `birth_date` = COALESCE(`birth_date`, '1977-11-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 90;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Aaron Eckhart'),
    `birth_date` = COALESCE(`birth_date`, '1968-03-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 91;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Idris Elba'),
    `birth_date` = COALESCE(`birth_date`, '1972-09-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '塞拉利昂、英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國演員。')
WHERE `id` = 92;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Dave Bautista'),
    `birth_date` = COALESCE(`birth_date`, '1969-01-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員和職業摔跤手。')
WHERE `id` = 93;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Gwyneth Paltrow'),
    `birth_date` = COALESCE(`birth_date`, '1972-09-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員（Gwyneth Paltrow）。')
WHERE `id` = 94;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Tom Holland'),
    `birth_date` = COALESCE(`birth_date`, '1996-06-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员和舞者 (1996—)。')
WHERE `id` = 95;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Vin Diesel'),
    `birth_date` = COALESCE(`birth_date`, '1967-07-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、制片人。')
WHERE `id` = 96;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 97;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Meat Loaf'),
    `birth_date` = COALESCE(`birth_date`, '1947-09-27'),
    `death_date` = COALESCE(`death_date`, '2022-01-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American singer and actor (1947–2022)。')
WHERE `id` = 98;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1954-02-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 99;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jared Leto'),
    `birth_date` = COALESCE(`birth_date`, '1971-12-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 100;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Helena Bonham Carter'),
    `birth_date` = COALESCE(`birth_date`, '1966-05-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员。')
WHERE `id` = 101;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-01-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、配音员。')
WHERE `id` = 102;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-06-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Canadian actor。')
WHERE `id` = 103;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1950-04-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 104;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1945-11-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American film, television and stage actor。')
WHERE `id` = 105;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Uma Thurman'),
    `birth_date` = COALESCE(`birth_date`, '1970-04-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员（Uma Thurman）。')
WHERE `id` = 106;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Harvey Keitel'),
    `birth_date` = COALESCE(`birth_date`, '1939-05-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '罗马尼亚、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 107;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Bruce Willis'),
    `birth_date` = COALESCE(`birth_date`, '1955-03-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 108;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ving Rhames'),
    `birth_date` = COALESCE(`birth_date`, '1959-05-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 109;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Tim Roth'),
    `birth_date` = COALESCE(`birth_date`, '1961-05-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國演員。')
WHERE `id` = 110;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Gary Sinise'),
    `birth_date` = COALESCE(`birth_date`, '1955-03-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、导演。')
WHERE `id` = 111;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1947-04-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '電影演員。')
WHERE `id` = 112;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Robin Wright'),
    `birth_date` = COALESCE(`birth_date`, '1966-04-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员（Robin Wright）。')
WHERE `id` = 113;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Sally Field'),
    `birth_date` = COALESCE(`birth_date`, '1946-11-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 114;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1957-03-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor and director。')
WHERE `id` = 115;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Natalie Portman'),
    `birth_date` = COALESCE(`birth_date`, '1981-06-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、以色列'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '娜塔莉·波特曼（Natalie Portman）是以色列裔美国演员，出生于1981 年 6 月 9 日。')
WHERE `id` = 116;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jeremy Renner'),
    `birth_date` = COALESCE(`birth_date`, '1971-01-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 117;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-06-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (b. 1975)。')
WHERE `id` = 118;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1951-09-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 119;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Carrie-Anne Moss'),
    `birth_date` = COALESCE(`birth_date`, '1967-08-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Canadian actress, producer and model (born 1967)。')
WHERE `id` = 120;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1933-11-15'),
    `death_date` = COALESCE(`death_date`, '2001-09-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (1933–2001)。')
WHERE `id` = 121;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Kerry Washington'),
    `birth_date` = COALESCE(`birth_date`, '1977-01-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 122;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jamie Foxx'),
    `birth_date` = COALESCE(`birth_date`, '1967-12-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国艺人。')
WHERE `id` = 123;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-11-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1971)。')
WHERE `id` = 124;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Liv Tyler'),
    `birth_date` = COALESCE(`birth_date`, '1977-07-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 125;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ian Holm'),
    `birth_date` = COALESCE(`birth_date`, '1931-09-12'),
    `death_date` = COALESCE(`death_date`, '2020-06-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actor (1931–2020)。')
WHERE `id` = 126;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Dominic Monaghan'),
    `birth_date` = COALESCE(`birth_date`, '1976-12-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'German-born British actor。')
WHERE `id` = 127;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'John Rhys-Davies'),
    `birth_date` = COALESCE(`birth_date`, '1944-05-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '约翰·里斯-戴维斯（John Rhys-Davies）是来自英国的男艺人，职业包括演员、电视演员、电影演员、舞台演员，出生于1944 年 5 月 5 日。英文资料简介：Welsh actor。')
WHERE `id` = 128;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1957-05-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 129;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michelle Williams'),
    `birth_date` = COALESCE(`birth_date`, '1980-09-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 130;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress。')
WHERE `id` = 131;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Max von Sydow'),
    `birth_date` = COALESCE(`birth_date`, '1929-04-10'),
    `death_date` = COALESCE(`death_date`, '2020-03-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国、瑞典'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '瑞典男演员（Max von Sydow，1929—2020）。')
WHERE `id` = 132;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-04-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American filmmaker and actor。')
WHERE `id` = 133;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Mélanie Laurent'),
    `birth_date` = COALESCE(`birth_date`, '1983-02-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '梅拉尼·罗兰（Mélanie Laurent）是来自法国的女艺人，职业包括电影导演、编剧、模特儿、电影演员，出生于1983 年 2 月 21 日。英文资料简介：French actress, model, director and writer。')
WHERE `id` = 134;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michael Fassbender'),
    `birth_date` = COALESCE(`birth_date`, '1977-04-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '德国、爱尔兰、西德'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '爱尔兰演员。')
WHERE `id` = 135;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Diane Kruger'),
    `birth_date` = COALESCE(`birth_date`, '1976-07-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '德国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '德国模特、演员。')
WHERE `id` = 136;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Brad Dourif'),
    `birth_date` = COALESCE(`birth_date`, '1950-03-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1950)。')
WHERE `id` = 137;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1952-06-26'),
    `death_date` = COALESCE(`death_date`, '2024-01-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 138;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大演員。')
WHERE `id` = 139;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1958-08-18'),
    `death_date` = COALESCE(`death_date`, '2018-02-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1958-2018)。')
WHERE `id` = 140;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Talia Shire'),
    `birth_date` = COALESCE(`birth_date`, '1946-04-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 141;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1952-01-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 142;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1933-09-04'),
    `death_date` = COALESCE(`death_date`, '1988-12-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '理查德·萨尔瓦托雷·卡斯特拉诺是来自美国的男艺人，职业包括演员、舞台演员、电视演员、电影演员，出生于1933 年 9 月 4 日，于1988 年 12 月 10 日去世。英文资料简介：American actor (1933–1988)。')
WHERE `id` = 143;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1935-08-12'),
    `death_date` = COALESCE(`death_date`, '1978-03-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1935–1978)。')
WHERE `id` = 144;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'James Caan'),
    `birth_date` = COALESCE(`birth_date`, '1940-03-26'),
    `death_date` = COALESCE(`death_date`, '2022-07-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員（1940—2022）。')
WHERE `id` = 145;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Alec Guinness'),
    `birth_date` = COALESCE(`birth_date`, '1914-04-02'),
    `death_date` = COALESCE(`death_date`, '2000-08-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员 (1914–2000)。')
WHERE `id` = 146;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1935-07-01'),
    `death_date` = COALESCE(`death_date`, '2020-11-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English bodybuilder, weightlifter, and actor (1935–2020)。')
WHERE `id` = 147;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Peter Cushing'),
    `birth_date` = COALESCE(`birth_date`, '1913-05-26'),
    `death_date` = COALESCE(`death_date`, '1994-08-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、大不列颠及爱尔兰联合王国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actor (1913–1994)。')
WHERE `id` = 148;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'James Earl Jones'),
    `birth_date` = COALESCE(`birth_date`, '1931-01-17'),
    `death_date` = COALESCE(`death_date`, '2024-09-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员（1931—2024）。')
WHERE `id` = 149;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Claudia Wells'),
    `birth_date` = COALESCE(`birth_date`, '1966-07-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、马来西亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 150;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-04-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国电影演员及导演。')
WHERE `id` = 151;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Christopher Lloyd'),
    `birth_date` = COALESCE(`birth_date`, '1938-10-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1938)。')
WHERE `id` = 152;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-04-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '托马斯·F·威尔森是美国演员，出生于1959 年 4 月 15 日。')
WHERE `id` = 153;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-05-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 154;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michael J. Fox'),
    `birth_date` = COALESCE(`birth_date`, '1961-06-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 155;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1992-04-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利演员。')
WHERE `id` = 156;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Joaquin Phoenix'),
    `birth_date` = COALESCE(`birth_date`, '1974-10-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员，监制。')
WHERE `id` = 157;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1938-02-13'),
    `death_date` = COALESCE(`death_date`, '1999-05-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actor (1938–1999)。')
WHERE `id` = 158;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-07-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '丹麦王国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '丹麥女演員。')
WHERE `id` = 159;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1938-10-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國演員和電影導演。')
WHERE `id` = 160;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Richard Harris'),
    `birth_date` = COALESCE(`birth_date`, '1930-10-01'),
    `death_date` = COALESCE(`death_date`, '2002-10-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '爱尔兰'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '理查德·哈里斯（Richard Harris）是愛爾蘭演員、歌手、電影導演（1930—2002），出生于1930 年 10 月 1 日，于2002 年 10 月 25 日去世。')
WHERE `id` = 161;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Russell Crowe'),
    `birth_date` = COALESCE(`birth_date`, '1964-04-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚、新西兰'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '新西蘭男演員。')
WHERE `id` = 162;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2004-09-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '安东尼·冈萨雷斯是美國演員，出生于2004 年 9 月 23 日。')
WHERE `id` = 163;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Mexican actor (born 1973)。')
WHERE `id` = 164;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Gael García Bernal'),
    `birth_date` = COALESCE(`birth_date`, '1978-11-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Mexican actor and producer。')
WHERE `id` = 165;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1938-07-25'),
    `death_date` = COALESCE(`death_date`, '2025-05-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American choreographer (1938–2025)。')
WHERE `id` = 166;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-10-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 167;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-01-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國男演員。')
WHERE `id` = 168;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-03-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大、大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國男演員。')
WHERE `id` = 169;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-02-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '曹汝贞是韓國女演員，出生于1981 年 2 月 10 日。')
WHERE `id` = 170;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-09-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '朴素丹是韓國女演員，出生于1991 年 9 月 8 日。')
WHERE `id` = 171;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-03-02'),
    `death_date` = COALESCE(`death_date`, '2023-12-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韩国演员 (1975-2023)。')
WHERE `id` = 172;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-01-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韩国女演员。')
WHERE `id` = 173;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1956-02-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 174;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jeremy Irons'),
    `birth_date` = COALESCE(`birth_date`, '1948-09-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员。')
WHERE `id` = 175;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1949-09-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 176;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Moira Kelly'),
    `birth_date` = COALESCE(`birth_date`, '1968-03-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (b. 1968)。')
WHERE `id` = 177;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Matthew Broderick'),
    `birth_date` = COALESCE(`birth_date`, '1962-03-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員（1962年生）。')
WHERE `id` = 178;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1953-10-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 179;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-04-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大演員。')
WHERE `id` = 180;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1940-01-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 181;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michael Clarke Duncan'),
    `birth_date` = COALESCE(`birth_date`, '1957-12-10'),
    `death_date` = COALESCE(`death_date`, '2012-09-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员（1957—2012）。')
WHERE `id` = 182;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michael Jeter'),
    `birth_date` = COALESCE(`birth_date`, '1952-08-26'),
    `death_date` = COALESCE(`death_date`, '2003-03-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1952–2003)。')
WHERE `id` = 183;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-09-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 184;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-10-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American former actor (born 1972)。')
WHERE `id` = 185;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1917-04-16'),
    `death_date` = COALESCE(`death_date`, '2007-04-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1917–2007)。')
WHERE `id` = 186;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1924-04-14'),
    `death_date` = COALESCE(`death_date`, '2003-06-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actor (1924-2003)。')
WHERE `id` = 187;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Shelley Duvall'),
    `birth_date` = COALESCE(`birth_date`, '1949-07-07'),
    `death_date` = COALESCE(`death_date`, '2024-07-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 188;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1940-03-07'),
    `death_date` = COALESCE(`death_date`, '2025-07-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '上条恒彦是来自日本的男艺人，职业包括演员，出生于1940 年 3 月 7 日，于2025 年 7 月 22 日去世。英文资料简介：Japanese actor and voice actor (1940-2025)。')
WHERE `id` = 189;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-05-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese actor and voice actor。')
WHERE `id` = 190;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1952-05-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '夏木真理是来自日本的女艺人，职业包括歌手、舞者、演员、爵士音乐家，出生于1952 年 5 月 2 日。英文资料简介：Japanese actor and singer。')
WHERE `id` = 191;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-08-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女演員。')
WHERE `id` = 192;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-06-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女演員。')
WHERE `id` = 193;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1937-04-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1937)。')
WHERE `id` = 194;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-01-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法國女演員。')
WHERE `id` = 195;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1963-04-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法國女演員。')
WHERE `id` = 196;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Omar Sy'),
    `birth_date` = COALESCE(`birth_date`, '1978-01-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法国影视演员、喜剧演员。')
WHERE `id` = 197;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-07-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'French actress (1977)。')
WHERE `id` = 198;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-12-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'French actress, film director and screenwriter。')
WHERE `id` = 199;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-09-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法國演員。')
WHERE `id` = 200;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1944-08-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 201;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Anthony Hopkins'),
    `birth_date` = COALESCE(`birth_date`, '1937-12-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '威尔士男演员。')
WHERE `id` = 202;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1941-01-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國海軍陸戰隊和演員。')
WHERE `id` = 203;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jodie Foster'),
    `birth_date` = COALESCE(`birth_date`, '1962-11-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员（Jodie Foster）。')
WHERE `id` = 204;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Rebecca Hall'),
    `birth_date` = COALESCE(`birth_date`, '1982-05-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國女演員。')
WHERE `id` = 205;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Hugh Jackman'),
    `birth_date` = COALESCE(`birth_date`, '1968-10-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '澳洲演员及监制。')
WHERE `id` = 206;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-10-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 207;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-11-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 208;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Oscar Isaac'),
    `birth_date` = COALESCE(`birth_date`, '1979-03-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、危地马拉'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '瓜地馬拉裔美國男演員。')
WHERE `id` = 209;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-03-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '格蕾塔·李是美国韩裔女演员，出生于1983 年 3 月 7 日。')
WHERE `id` = 210;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Lily Tomlin'),
    `birth_date` = COALESCE(`birth_date`, '1939-09-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 211;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-04-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '以色列、加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '乔纳森·萨加尔是来自以色列的男艺人，职业包括演员、电影导演、编剧、舞台演员，出生于1959 年 4 月 23 日。英文资料简介：Israeli actor and director。')
WHERE `id` = 212;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-11-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English actress。')
WHERE `id` = 213;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ralph Fiennes'),
    `birth_date` = COALESCE(`birth_date`, '1962-12-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、塞尔维亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员。')
WHERE `id` = 214;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Embeth Davidtz'),
    `birth_date` = COALESCE(`birth_date`, '1965-08-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '南非、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 215;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Liam Neeson'),
    `birth_date` = COALESCE(`birth_date`, '1952-06-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、爱尔兰、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '演员。')
WHERE `id` = 216;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-10-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 217;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-11-29'),
    `death_date` = COALESCE(`death_date`, '2023-03-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员 (1961-2023)。')
WHERE `id` = 218;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-01-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '爱德华·伯恩斯是来自美国的男艺人，职业包括演员、编剧、电影制片人、电影演员，出生于1968 年 1 月 29 日。英文资料简介：American actor and director。')
WHERE `id` = 219;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1956-03-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 220;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1984-12-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 222;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-10-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 223;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1933-06-20'),
    `death_date` = COALESCE(`death_date`, '2019-12-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 224;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-10-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 225;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jean Reno'),
    `birth_date` = COALESCE(`birth_date`, '1948-07-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国、西班牙'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法国男演员（1948-）。')
WHERE `id` = 226;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1954-12-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 227;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-04-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Australian actor (born 1989)。')
WHERE `id` = 228;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Andrew Garfield'),
    `birth_date` = COALESCE(`birth_date`, '1983-08-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國裔美國男演員。')
WHERE `id` = 229;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Vince Vaughn'),
    `birth_date` = COALESCE(`birth_date`, '1970-03-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1970)。')
WHERE `id` = 230;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-02-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '澳大利亞演員。')
WHERE `id` = 231;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Sam Worthington'),
    `birth_date` = COALESCE(`birth_date`, '1976-08-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '澳大利亚男演员。')
WHERE `id` = 232;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1939-04-13'),
    `death_date` = COALESCE(`death_date`, '2022-07-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1939–2022)。')
WHERE `id` = 233;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1954-10-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 234;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ray Liotta'),
    `birth_date` = COALESCE(`birth_date`, '1954-12-18'),
    `death_date` = COALESCE(`death_date`, '2022-05-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1954–2022)。')
WHERE `id` = 235;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-04-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actress and producer。')
WHERE `id` = 236;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1923-05-05'),
    `death_date` = COALESCE(`death_date`, '2002-02-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (1923–2002)。')
WHERE `id` = 237;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1946-04-03'),
    `death_date` = COALESCE(`death_date`, '2024-12-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '西班牙'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '西班牙女演員。')
WHERE `id` = 238;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Roberto Benigni'),
    `birth_date` = COALESCE(`birth_date`, '1952-10-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利电影导演、演员。')
WHERE `id` = 239;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1953-04-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利演员。')
WHERE `id` = 240;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1973-07-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American stand-up comedian and actor。')
WHERE `id` = 241;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-10-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 242;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-10-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '保加利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '迪米特·D·马里诺夫是来自保加利亚的男艺人，职业包括演员，出生于1964 年 10 月 6 日。英文资料简介：Bulgarian-American actor。')
WHERE `id` = 243;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-09-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 244;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ethan Hawke'),
    `birth_date` = COALESCE(`birth_date`, '1970-11-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員和作家。')
WHERE `id` = 245;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-01-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 246;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Robert Sean Leonard'),
    `birth_date` = COALESCE(`birth_date`, '1969-02-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 247;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Robin Williams'),
    `birth_date` = COALESCE(`birth_date`, '1951-07-21'),
    `death_date` = COALESCE(`death_date`, '2014-08-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员（1951—2014）。')
WHERE `id` = 248;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-01-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 249;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1998-01-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女演員。')
WHERE `id` = 250;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-12-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '岛崎信长是日本男性配音員，出生于1988 年 12 月 6 日。')
WHERE `id` = 251;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-11-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男演員。')
WHERE `id` = 252;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-10-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男性配音員。')
WHERE `id` = 253;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-05-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 254;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-08-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员、歌手。')
WHERE `id` = 255;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-08-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '詹妮弗·林是来自美国的女艺人，职业包括演员、电视演员、电影演员、配音员，出生于1974 年 8 月 24 日。英文资料简介：American actress。')
WHERE `id` = 256;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1951-11-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '贝弗利·德安杰洛是美國女演員，出生于1951 年 11 月 15 日。')
WHERE `id` = 257;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-05-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 258;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Danny DeVito'),
    `birth_date` = COALESCE(`birth_date`, '1944-11-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員、喜劇家、導演、製作人。')
WHERE `id` = 259;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1927-01-26'),
    `death_date` = COALESCE(`death_date`, '1976-08-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1927-1976)。')
WHERE `id` = 260;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Louise Fletcher'),
    `birth_date` = COALESCE(`birth_date`, '1934-07-22'),
    `death_date` = COALESCE(`death_date`, '2022-09-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 261;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-03-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '伊崎充则是来自日本的男艺人，职业包括演员，出生于1977 年 3 月 17 日。英文资料简介：Japanese actor and seiyū。')
WHERE `id` = 262;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1941-06-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '倍赏千惠子是来自日本的女艺人，职业包括演员、歌手、录音艺术家，出生于1941 年 6 月 29 日。英文资料简介：Japanese actress and singer (1941-)。')
WHERE `id` = 263;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-11-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男演員、歌手。')
WHERE `id` = 264;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1935-05-15'),
    `death_date` = COALESCE(`death_date`, '2026-06-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美轮明宏是日本演员、歌手，出生于1935 年 5 月 15 日，于2026 年 6 月 20 日去世。')
WHERE `id` = 265;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Anthony Perkins'),
    `birth_date` = COALESCE(`birth_date`, '1932-04-04'),
    `death_date` = COALESCE(`death_date`, '1992-09-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1932–1992)。')
WHERE `id` = 266;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Janet Leigh'),
    `birth_date` = COALESCE(`birth_date`, '1927-07-06'),
    `death_date` = COALESCE(`death_date`, '2004-10-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 267;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1931-04-08'),
    `death_date` = COALESCE(`death_date`, '2018-02-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American film actor and former Ambassador to Mexico (1931–2018)。')
WHERE `id` = 268;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1907-06-27'),
    `death_date` = COALESCE(`death_date`, '1991-01-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '约翰·麦金太尔是来自美国的男艺人，职业包括演员、舞台演员、电视演员、电影演员，出生于1907 年 6 月 27 日，于1991 年 1 月 30 日去世。英文资料简介：American character actor (1907-1991)。')
WHERE `id` = 269;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1930-08-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 270;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-09-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actor。')
WHERE `id` = 271;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1926-08-06'),
    `death_date` = COALESCE(`death_date`, '2016-01-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、大不列颠及爱尔兰联合王国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actor (1926–2016)。')
WHERE `id` = 272;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-09-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '德国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '德国男演员。')
WHERE `id` = 273;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1946-05-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress, columnist and comedian。')
WHERE `id` = 274;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-07-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress and presenter (born 1974)。')
WHERE `id` = 275;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Adrien Brody'),
    `birth_date` = COALESCE(`birth_date`, '1973-04-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国男演员。')
WHERE `id` = 276;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1914-06-18'),
    `death_date` = COALESCE(`death_date`, '1998-08-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1914-1998)。')
WHERE `id` = 277;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Henry Fonda'),
    `birth_date` = COALESCE(`birth_date`, '1905-05-16'),
    `death_date` = COALESCE(`death_date`, '1982-08-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 278;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1911-12-08'),
    `death_date` = COALESCE(`death_date`, '1976-02-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演員。')
WHERE `id` = 279;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1922-04-27'),
    `death_date` = COALESCE(`death_date`, '2012-12-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1922–2012)。')
WHERE `id` = 280;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1916-09-12'),
    `death_date` = COALESCE(`death_date`, '1990-12-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1916–1990)。')
WHERE `id` = 281;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1925-02-03'),
    `death_date` = COALESCE(`death_date`, '2005-06-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '约翰·菲尔德是来自美国的男艺人，职业包括演员、配音演员、舞台演员、电视演员，出生于1925 年 2 月 3 日，于2005 年 6 月 25 日去世。英文资料简介：American actor (1925–2005)。')
WHERE `id` = 282;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-04-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '刘智泰是韩国男演员、电影导演，出生于1976 年 4 月 13 日。')
WHERE `id` = 283;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-06-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韩国演员。')
WHERE `id` = 284;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-01-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '姜惠贞是来自韩国的女艺人，职业包括演员、电影演员、模特儿、舞台演员，出生于1982 年 1 月 4 日。英文资料简介：South Korean actress, born 1982。')
WHERE `id` = 285;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-04-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國男演員。')
WHERE `id` = 286;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-01-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '池大汉是来自韩国的男艺人，职业包括演员、电影演员、电视演员、舞台演员，出生于1969 年 1 月 1 日。英文资料简介：South Korean actor, 1969。')
WHERE `id` = 287;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-10-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韩国男演员。')
WHERE `id` = 288;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Clint Eastwood'),
    `birth_date` = COALESCE(`birth_date`, '1930-05-31'),
    `death_date` = COALESCE(`death_date`, '2026-12-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員、電影導演（1930-2026）。')
WHERE `id` = 289;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Eli Wallach'),
    `birth_date` = COALESCE(`birth_date`, '1915-12-07'),
    `death_date` = COALESCE(`death_date`, '2014-06-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1915–2014)。')
WHERE `id` = 290;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1941-03-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利女演员。')
WHERE `id` = 291;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Lee Van Cleef'),
    `birth_date` = COALESCE(`birth_date`, '1925-01-09'),
    `death_date` = COALESCE(`death_date`, '1989-12-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1925–1989)。')
WHERE `id` = 292;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1929-07-19'),
    `death_date` = COALESCE(`death_date`, '1996-04-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (1929–1996)。')
WHERE `id` = 293;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1924-04-10'),
    `death_date` = COALESCE(`death_date`, '2010-06-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (1924-2010)。')
WHERE `id` = 294;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-06-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国电影演员、音乐人。')
WHERE `id` = 295;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-10-17'),
    `death_date` = COALESCE(`death_date`, '2008-12-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 296;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1936-12-23'),
    `death_date` = COALESCE(`death_date`, '2023-06-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1936–2023)。')
WHERE `id` = 297;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1937-11-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 298;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Martin Sheen'),
    `birth_date` = COALESCE(`birth_date`, '1940-08-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '爱尔兰、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員（Martin Sheen）。')
WHERE `id` = 299;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1951-09-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本演員。')
WHERE `id` = 300;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-10-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese voice actor。')
WHERE `id` = 301;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-04-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女演員。')
WHERE `id` = 302;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-10-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '石田百合子是日本女演員，出生于1969 年 10 月 3 日。')
WHERE `id` = 303;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-12-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '西村雅彦是日本男演員，出生于1960 年 12 月 12 日。')
WHERE `id` = 304;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-05-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 305;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Olivia Colman'),
    `birth_date` = COALESCE(`birth_date`, '1974-01-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'NON_BINARY'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员。')
WHERE `id` = 306;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Antonio Banderas'),
    `birth_date` = COALESCE(`birth_date`, '1960-08-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '西班牙'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '西班牙演員。')
WHERE `id` = 307;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Florence Pugh'),
    `birth_date` = COALESCE(`birth_date`, '1996-01-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员。')
WHERE `id` = 308;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-06-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '巴西的演员。')
WHERE `id` = 309;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Salma Hayek'),
    `birth_date` = COALESCE(`birth_date`, '1966-09-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、埃及、墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '墨西哥-美国女演员、导演（Salma Hayek）。')
WHERE `id` = 310;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Octavia Spencer'),
    `birth_date` = COALESCE(`birth_date`, '1970-05-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 311;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Bryce Dallas Howard'),
    `birth_date` = COALESCE(`birth_date`, '1981-03-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員、電影製片人。')
WHERE `id` = 312;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Viola Davis'),
    `birth_date` = COALESCE(`birth_date`, '1965-08-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 313;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Emma Stone'),
    `birth_date` = COALESCE(`birth_date`, '1988-11-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '艾玛·斯通（Emma Stone）是美国演员，出生于1988 年 11 月 6 日。')
WHERE `id` = 314;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '阿娜·欧蕾利是来自美国的女艺人，职业包括演员、电视演员、电影演员。英文资料简介：actress。')
WHERE `id` = 315;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-04-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '德国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '德国女演员。')
WHERE `id` = 316;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Ryan Gosling'),
    `birth_date` = COALESCE(`birth_date`, '1980-11-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大演員。')
WHERE `id` = 317;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-03-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 318;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-01-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 319;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-05-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 320;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American puppet designer (born 1984)。')
WHERE `id` = 321;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-02-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Brazilian actor and model。')
WHERE `id` = 322;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-05-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '亚历桑德雷·罗德里格斯是巴西的演员，出生于1983 年 5 月 21 日。')
WHERE `id` = 323;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-06-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Brazilian actor。')
WHERE `id` = 324;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1984-06-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '巴西的演员。')
WHERE `id` = 325;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-09-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Brazilian actor。')
WHERE `id` = 326;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-06-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 327;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Sadie Sink'),
    `birth_date` = COALESCE(`birth_date`, '2002-04-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '萨迪·辛克（Sadie Sink）是美國演員，出生于2002 年 4 月 16 日。')
WHERE `id` = 328;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Zendaya'),
    `birth_date` = COALESCE(`birth_date`, '1996-09-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員、歌手。')
WHERE `id` = 329;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1902-02-14'),
    `death_date` = COALESCE(`death_date`, '1969-02-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress and vaudevillian (1902-1969)。')
WHERE `id` = 330;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1909-03-20'),
    `death_date` = COALESCE(`death_date`, '1967-05-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 331;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Grace Kelly'),
    `birth_date` = COALESCE(`birth_date`, '1929-11-12'),
    `death_date` = COALESCE(`death_date`, '1982-09-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '摩纳哥、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '摩納哥王妃。')
WHERE `id` = 332;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1914-03-20'),
    `death_date` = COALESCE(`death_date`, '1968-11-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1914–1968)。')
WHERE `id` = 333;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1917-05-21'),
    `death_date` = COALESCE(`death_date`, '1993-09-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Canadian actor (1917–1993)。')
WHERE `id` = 334;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1946-11-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '山口明美是来自日本的女艺人，职业包括演员，出生于1946 年 11 月 23 日。英文资料简介：Japanese actor and seiyū。')
WHERE `id` = 336;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1948-09-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '志乃原良子是来自日本的女艺人，职业包括演员，出生于1948 年 9 月 10 日。英文资料简介：Japanese actor。')
WHERE `id` = 337;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '白石绫乃是来自日本的女艺人，职业包括声优、童星。英文资料简介：Japanese seiyū。')
WHERE `id` = 338;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本演員。')
WHERE `id` = 339;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-07-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '伊丽莎白·麦戈文是来自美国的女艺人，职业包括演员、创作歌手、电视演员、舞台演员，出生于1961 年 7 月 18 日。英文资料简介：American actress。')
WHERE `id` = 341;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1943-08-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 342;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1940-04-30'),
    `death_date` = COALESCE(`death_date`, '2023-10-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1940–2023)。')
WHERE `id` = 343;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'James Woods'),
    `birth_date` = COALESCE(`birth_date`, '1947-04-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國電影，舞台和電視演員。')
WHERE `id` = 344;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-12-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员（Claire Forlani）。')
WHERE `id` = 345;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-10-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress。')
WHERE `id` = 346;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1995-03-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 347;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1992-08-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 348;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Moisés Arias'),
    `birth_date` = COALESCE(`birth_date`, '1994-04-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、哥伦比亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 349;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-12-07'),
    `death_date` = COALESCE(`death_date`, '2025-10-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 350;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1874-03-05'),
    `death_date` = COALESCE(`death_date`, '1965-10-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British-American actor。')
WHERE `id` = 351;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Donna Reed'),
    `birth_date` = COALESCE(`birth_date`, '1921-01-27'),
    `death_date` = COALESCE(`death_date`, '1986-01-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American film and television actress。')
WHERE `id` = 352;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Thomas Mitchell'),
    `birth_date` = COALESCE(`birth_date`, '1892-07-11'),
    `death_date` = COALESCE(`death_date`, '1962-12-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor, playwright and screenwriter (1892-1962)。')
WHERE `id` = 353;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1888-05-03'),
    `death_date` = COALESCE(`death_date`, '1981-01-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (1888/1889–1981)。')
WHERE `id` = 354;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Lionel Barrymore'),
    `birth_date` = COALESCE(`birth_date`, '1878-04-28'),
    `death_date` = COALESCE(`death_date`, '1954-11-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '演員，導演，編劇 (1878-1954)。')
WHERE `id` = 355;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1906-06-16'),
    `death_date` = COALESCE(`death_date`, '1988-05-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (1906–1988)。')
WHERE `id` = 356;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Claudia Cardinale'),
    `birth_date` = COALESCE(`birth_date`, '1938-04-15'),
    `death_date` = COALESCE(`death_date`, '2025-09-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利女演员 (1938–2025)。')
WHERE `id` = 357;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1925-03-17'),
    `death_date` = COALESCE(`death_date`, '2015-12-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (1925-2015)。')
WHERE `id` = 358;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jason Robards'),
    `birth_date` = COALESCE(`birth_date`, '1922-07-26'),
    `death_date` = COALESCE(`death_date`, '2000-12-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '杰森·罗巴兹（Jason Robards）是美国男演员（Jason Robards，1922—2000），出生于1922 年 7 月 26 日，于2000 年 12 月 26 日去世。')
WHERE `id` = 359;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Charles Bronson'),
    `birth_date` = COALESCE(`birth_date`, '1921-11-03'),
    `death_date` = COALESCE(`death_date`, '2003-08-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 360;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1963-04-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利女演员。')
WHERE `id` = 361;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Philippe Noiret'),
    `birth_date` = COALESCE(`birth_date`, '1930-10-01'),
    `death_date` = COALESCE(`death_date`, '2006-11-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法国电影演员（1930—2006）。')
WHERE `id` = 362;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-11-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利演员。')
WHERE `id` = 363;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-11-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利女演员。')
WHERE `id` = 364;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1941-07-13'),
    `death_date` = COALESCE(`death_date`, '2022-04-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法國演員和電影製片人。')
WHERE `id` = 365;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-11-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利、澳大利亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor (born 1971)。')
WHERE `id` = 366;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-05-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Canadian actor and comedian。')
WHERE `id` = 367;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Rashida Jones'),
    `birth_date` = COALESCE(`birth_date`, '1976-02-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '演员、模特、音乐家。')
WHERE `id` = 368;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Norm Macdonald'),
    `birth_date` = COALESCE(`birth_date`, '1959-10-17'),
    `death_date` = COALESCE(`death_date`, '2021-09-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大喜劇演員。')
WHERE `id` = 369;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2014-02-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 370;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-10-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 372;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-11-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1969)。')
WHERE `id` = 373;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1996-07-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國歌手及演員。')
WHERE `id` = 374;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-10-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '小野贤章是日本男性配音員，出生于1989 年 10 月 5 日。')
WHERE `id` = 375;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-05-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女性配音員。')
WHERE `id` = 376;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-01-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '金子有希是日本女性配音員，出生于1987 年 1 月 19 日。')
WHERE `id` = 377;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-08-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日野聪是日本男性配音員，出生于1978 年 8 月 4 日。')
WHERE `id` = 378;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-09-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '松冈祯丞是日本男性配音員，出生于1986 年 9 月 17 日。')
WHERE `id` = 379;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-11-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男性配音員。')
WHERE `id` = 380;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1994-10-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '鬼头明里是日本女性配音員，出生于1994 年 10 月 16 日。')
WHERE `id` = 381;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-11-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '印度'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '印度女演員。')
WHERE `id` = 382;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Kajol'),
    `birth_date` = COALESCE(`birth_date`, '1974-08-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '印度'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '印度女演员。')
WHERE `id` = 383;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Shah Rukh Khan'),
    `birth_date` = COALESCE(`birth_date`, '1965-11-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '印度'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '沙鲁克·汗（Shah Rukh Khan）是印度艺人，出生于1965 年 11 月 2 日。')
WHERE `id` = 384;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1949-05-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '印度'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Indian actress。')
WHERE `id` = 385;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-03-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '印度'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '印度演員。')
WHERE `id` = 386;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Amrish Puri'),
    `birth_date` = COALESCE(`birth_date`, '1932-06-22'),
    `death_date` = COALESCE(`death_date`, '2005-01-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '印度'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Indian actor (1932–2005)。')
WHERE `id` = 387;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-08-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '土耳其'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Turkish actor (born 1990)。')
WHERE `id` = 388;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-02-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '土耳其'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Turkish actor (born 1964)。')
WHERE `id` = 389;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-10-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '土耳其'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Turkish actor and director (born 1974)。')
WHERE `id` = 390;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '土耳其'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Yıldıray Şahinler是来自土耳其的男艺人，职业包括演员。英文资料简介：Turkish actor (born 1966)。')
WHERE `id` = 391;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-05-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '土耳其'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Turkish actor (born 1971)。')
WHERE `id` = 392;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2011-03-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '土耳其'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Turkish actor (born 2011)。')
WHERE `id` = 393;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Toshirō Mifune'),
    `birth_date` = COALESCE(`birth_date`, '1920-04-01'),
    `death_date` = COALESCE(`death_date`, '1997-12-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese actor (1920–1997)。')
WHERE `id` = 394;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1932-12-13'),
    `death_date` = COALESCE(`death_date`, '2025-11-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '仲代达矢是日本演員，出生于1932 年 12 月 13 日，于2025 年 11 月 8 日去世。')
WHERE `id` = 395;

UPDATE `actors` SET
    `death_date` = COALESCE(`death_date`, '1975-07-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加东大介是日本演員，于1975 年 7 月 31 日去世。')
WHERE `id` = 396;

UPDATE `actors` SET
    `death_date` = COALESCE(`death_date`, '1999-11-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '千秋实是日本演員，于1999 年 11 月 1 日去世。')
WHERE `id` = 397;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1913-11-15'),
    `death_date` = COALESCE(`death_date`, '1985-04-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '宫口精二是来自日本的男艺人，职业包括演员、电影演员，出生于1913 年 11 月 15 日，于1985 年 4 月 12 日去世。英文资料简介：Japanese Actor (1913-1985)。')
WHERE `id` = 398;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1894-02-20'),
    `death_date` = COALESCE(`death_date`, '1971-05-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '左卜全是来自日本的男艺人，职业包括演员、歌手，出生于1894 年 2 月 20 日，于1971 年 5 月 26 日去世。英文资料简介：actor (1894-1971)。')
WHERE `id` = 399;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1920-07-15'),
    `death_date` = COALESCE(`death_date`, '1998-04-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '稻叶义男是来自日本的男艺人，职业包括演员，出生于1920 年 7 月 15 日，于1998 年 4 月 20 日去世。英文资料简介：actor (1920-1998)。')
WHERE `id` = 400;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1868-02-23'),
    `death_date` = COALESCE(`death_date`, '1946-10-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1868-1946)。')
WHERE `id` = 401;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1886-01-11'),
    `death_date` = COALESCE(`death_date`, '1971-10-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'actor, comedian (1886-1971)。')
WHERE `id` = 402;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1894-02-26'),
    `death_date` = COALESCE(`death_date`, '1961-10-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1894-1961)。')
WHERE `id` = 403;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1887-03-11'),
    `death_date` = COALESCE(`death_date`, '1938-09-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1887-1938)。')
WHERE `id` = 404;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1903-11-12'),
    `death_date` = COALESCE(`death_date`, '1978-01-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '杰克·奥基是来自美国的男艺人，职业包括喜剧演员、电影演员、电视演员、演员，出生于1903 年 11 月 12 日，于1978 年 1 月 23 日去世。英文资料简介：American actor (1903–1978)。')
WHERE `id` = 405;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1894-09-12'),
    `death_date` = COALESCE(`death_date`, '1971-09-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '比利·吉尔伯特是来自美国的男艺人，职业包括电影演员、喜剧演员、电影导演、配音员，出生于1894 年 9 月 12 日，于1971 年 9 月 23 日去世。英文资料简介：American comedian and actor (1894–1971)。')
WHERE `id` = 406;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1903-02-27'),
    `death_date` = COALESCE(`death_date`, '1980-07-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'actor (1903-1980)。')
WHERE `id` = 407;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-11-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '大仓正章是日本男性配音員，出生于1961 年 11 月 5 日。')
WHERE `id` = 408;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-02-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '岩男润子是来自日本的女艺人，职业包括歌手、电台主持，出生于1970 年 2 月 18 日。英文资料简介：Japanese voice actress and singer。')
WHERE `id` = 409;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-11-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女性配音員。')
WHERE `id` = 410;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1958-06-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '盐屋翼是来自日本的男艺人，职业包括演员，出生于1958 年 6 月 24 日。英文资料简介：Japanese voice actor and actor。')
WHERE `id` = 411;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1944-02-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese voice actor and actor。')
WHERE `id` = 412;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1899-08-29'),
    `death_date` = COALESCE(`death_date`, '1973-07-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1899-1973)。')
WHERE `id` = 413;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1920-11-21'),
    `death_date` = COALESCE(`death_date`, '1988-08-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1920-1988)。')
WHERE `id` = 414;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Kirk Douglas'),
    `birth_date` = COALESCE(`birth_date`, '1916-12-09'),
    `death_date` = COALESCE(`death_date`, '2020-02-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1916–2020)。')
WHERE `id` = 415;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1926-08-08'),
    `death_date` = COALESCE(`death_date`, '2017-08-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1926–2017)。')
WHERE `id` = 416;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1890-02-18'),
    `death_date` = COALESCE(`death_date`, '1963-10-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1890–1963)。')
WHERE `id` = 417;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1914-02-17'),
    `death_date` = COALESCE(`death_date`, '1959-09-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1914-1959)。')
WHERE `id` = 418;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1907-09-21'),
    `death_date` = COALESCE(`death_date`, '1984-07-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American theater, film, and television actor (1907-1984)。')
WHERE `id` = 419;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1928-07-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 420;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Erich von Stroheim'),
    `birth_date` = COALESCE(`birth_date`, '1885-09-22'),
    `death_date` = COALESCE(`death_date`, '1957-05-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '奥匈帝国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Austrian actor and director (1885–1957)。')
WHERE `id` = 421;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'William Holden'),
    `birth_date` = COALESCE(`birth_date`, '1918-04-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '威廉·霍尔顿（William Holden）是美国演员，出生于1918 年 4 月 17 日。')
WHERE `id` = 422;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1914-03-19'),
    `death_date` = COALESCE(`death_date`, '1968-12-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American film and television character actor (1914-1968)。')
WHERE `id` = 423;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Gloria Swanson'),
    `birth_date` = COALESCE(`birth_date`, '1899-03-27'),
    `death_date` = COALESCE(`death_date`, '1983-04-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (1899–1983)。')
WHERE `id` = 424;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2017-06-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 425;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Conan O''Brien'),
    `birth_date` = COALESCE(`birth_date`, '1963-04-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國電視節目主持人和喜劇演員。')
WHERE `id` = 426;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Tim Allen'),
    `birth_date` = COALESCE(`birth_date`, '1953-06-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '蒂姆·艾伦（Tim Allen）是来自美国的男艺人，职业包括喜剧演员、电影导演、配音员、电影演员，出生于1953 年 6 月 13 日。英文资料简介：American actor and comedian。')
WHERE `id` = 427;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-04-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Canadian actor and writer。')
WHERE `id` = 428;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-11-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Franco-Canadian actress。')
WHERE `id` = 429;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1997-06-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大演員。')
WHERE `id` = 430;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1957-08-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国、加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'French actress。')
WHERE `id` = 431;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-01-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'French Canadian actor and comedian。')
WHERE `id` = 432;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-05-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大女演員。')
WHERE `id` = 433;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1916-10-19'),
    `death_date` = COALESCE(`death_date`, '2000-12-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '大卫·刘易斯是来自美国的男艺人，职业包括演员、电视演员，出生于1916 年 10 月 19 日，于2000 年 12 月 11 日去世。英文资料简介：American actor (1916-2000)。')
WHERE `id` = 434;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1908-08-30'),
    `death_date` = COALESCE(`death_date`, '1991-11-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 435;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1922-03-20'),
    `death_date` = COALESCE(`death_date`, '2002-04-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Canadian actor (1922-2002)。')
WHERE `id` = 436;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jack Lemmon'),
    `birth_date` = COALESCE(`birth_date`, '1925-02-08'),
    `death_date` = COALESCE(`death_date`, '2001-06-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員 (1925–2001)。')
WHERE `id` = 437;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Shirley MacLaine'),
    `birth_date` = COALESCE(`birth_date`, '1934-04-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '雪莉·麦克雷恩（Shirley MacLaine）是美国女演员，出生于1934 年 4 月 24 日。')
WHERE `id` = 438;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1914-11-02'),
    `death_date` = COALESCE(`death_date`, '2001-01-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1914–2001)。')
WHERE `id` = 439;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1882-09-05'),
    `death_date` = COALESCE(`death_date`, '1938-12-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1882–1938)。')
WHERE `id` = 440;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1908-04-12'),
    `death_date` = COALESCE(`death_date`, '1996-11-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (1908–1996)。')
WHERE `id` = 441;

UPDATE `actors` SET
    `death_date` = COALESCE(`death_date`, '1933-02-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '弗洛伦斯·李是来自美国的女艺人，职业包括演员、电影演员、舞台演员、编剧，于1933 年 2 月 17 日去世。英文资料简介：actress (1864)。')
WHERE `id` = 442;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2003-06-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加部亚门是来自日本的男艺人，职业包括演员，出生于2003 年 6 月 11 日。英文资料简介：Japanese actor and seiyū (2003–)。')
WHERE `id` = 443;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-03-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '大泽隆夫是日本男演员，出生于1968 年 3 月 11 日。')
WHERE `id` = 444;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2001-08-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese child actress。')
WHERE `id` = 445;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-11-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '宫崎葵是日本女演員，出生于1985 年 11 月 30 日。')
WHERE `id` = 446;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1995-06-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本演員。')
WHERE `id` = 447;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-03-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '黑木华是日本女演員，出生于1990 年 3 月 14 日。')
WHERE `id` = 448;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1939-08-21'),
    `death_date` = COALESCE(`death_date`, '2021-06-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '克兰伦斯·威廉姆斯三世是来自美国的男艺人，职业包括电视演员、电影演员、舞台演员、戏剧导演，出生于1939 年 8 月 21 日，于2021 年 6 月 4 日去世。英文资料简介：American actor (1939–2021)。')
WHERE `id` = 449;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1942-10-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor, film director and theatre director。')
WHERE `id` = 450;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-07-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 451;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-07-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'French actress and model。')
WHERE `id` = 452;

UPDATE `actors` SET
    `death_date` = COALESCE(`death_date`, '2016-09-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1953–2016)。')
WHERE `id` = 453;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'actor。')
WHERE `id` = 454;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-02-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '库尔特·麦金尼是美国演员，出生于1962 年 2 月 15 日。')
WHERE `id` = 455;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Jamaican-American actor。')
WHERE `id` = 456;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1984-01-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 457;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-07-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor, producer, and writer。')
WHERE `id` = 458;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1949-02-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 459;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-02-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 460;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1994-01-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '上田丽奈是日本女性配音員，出生于1994 年 1 月 17 日。')
WHERE `id` = 461;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-02-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '井泽诗织是日本女性配音員，出生于1987 年 2 月 1 日。')
WHERE `id` = 462;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-03-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女演員，配音演員和歌手（1980-）。')
WHERE `id` = 463;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '琳恩是日本女性配音員。')
WHERE `id` = 464;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-02-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '细谷佳正是日本男性聲優，出生于1982 年 2 月 10 日。')
WHERE `id` = 465;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-12-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 466;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-04-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor and comedian。')
WHERE `id` = 467;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-07-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國女演員。')
WHERE `id` = 468;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-11-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 469;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-09-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 470;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michael B. Jordan'),
    `birth_date` = COALESCE(`birth_date`, '1987-02-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '迈克尔·B·乔丹（Michael B. Jordan）是美國演員，出生于1987 年 2 月 9 日。')
WHERE `id` = 471;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1957-07-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '爱沙尼亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Jüri Lumiste是来自爱沙尼亚的男艺人，职业包括演员、戏剧导演，出生于1957 年 7 月 16 日。英文资料简介：Estonian actor and theatre director (born 1957)。')
WHERE `id` = 472;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1950-06-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '苏联、立陶宛'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Lithuanian actor。')
WHERE `id` = 473;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '苏联'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Russian actress。')
WHERE `id` = 474;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1927-07-30'),
    `death_date` = COALESCE(`death_date`, '1992-01-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '苏联、拉脱维亚'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Soviet-Latvian actor, screenwriter (1927-1992)。')
WHERE `id` = 475;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1949-01-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '苏联、立陶宛'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Lithuanian actor。')
WHERE `id` = 476;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-10-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '苏联、俄罗斯'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '阿列克谢·叶夫根耶维奇·克拉夫琴科是来自苏联的男艺人，职业包括演员、电视演员，出生于1969 年 10 月 10 日。英文资料简介：Soviet and Russian actor。')
WHERE `id` = 477;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-11-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese voice actress, actress, narrator and singer。')
WHERE `id` = 478;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-04-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男性配音員、旁白。')
WHERE `id` = 479;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-07-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '长泽美树是日本女性配音員，出生于1970 年 7 月 11 日。')
WHERE `id` = 480;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1994-01-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'JT·尼尔是美國演員，出生于1994 年 1 月 4 日。')
WHERE `id` = 481;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-03-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '克里斯·德埃利亚是来自美国的男艺人，职业包括喜剧演员、电影演员、电视演员、配音员，出生于1980 年 3 月 29 日。英文资料简介：American actor and comedian。')
WHERE `id` = 482;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Cara Delevingne'),
    `birth_date` = COALESCE(`birth_date`, '1992-08-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'NON_BINARY'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国模特，歌手，演员。')
WHERE `id` = 483;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Cuba Gooding Jr.'),
    `birth_date` = COALESCE(`birth_date`, '1968-01-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor。')
WHERE `id` = 484;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-03-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '冰岛'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Icelandic musician。')
WHERE `id` = 485;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jaden Smith'),
    `birth_date` = COALESCE(`birth_date`, '1998-07-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國歌手兼演員。')
WHERE `id` = 486;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1992-09-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '内田雄马是日本男性配音員，出生于1992 年 9 月 21 日。')
WHERE `id` = 487;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-11-14'),
    `death_date` = COALESCE(`death_date`, '2024-08-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '田中敦子是日本女性配音員（1962—2024），出生于1962 年 11 月 14 日，于2024 年 8 月 20 日去世。')
WHERE `id` = 488;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-09-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '福岛润是日本男性配音员，出生于1976 年 9 月 4 日。')
WHERE `id` = 489;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-05-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '藤井幸代是来自日本的女艺人，职业包括声优，出生于1985 年 5 月 8 日。英文资料简介：Japanese seiyū。')
WHERE `id` = 490;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1996-07-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本男演員。')
WHERE `id` = 491;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Charles Laughton'),
    `birth_date` = COALESCE(`birth_date`, '1899-07-01'),
    `death_date` = COALESCE(`death_date`, '1962-12-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 492;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Tyrone Power'),
    `birth_date` = COALESCE(`birth_date`, '1914-05-05'),
    `death_date` = COALESCE(`death_date`, '1958-11-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员（1914—1958）。')
WHERE `id` = 493;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Elsa Lanchester'),
    `birth_date` = COALESCE(`birth_date`, '1902-10-28'),
    `death_date` = COALESCE(`death_date`, '1986-12-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 494;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Marlene Dietrich'),
    `birth_date` = COALESCE(`birth_date`, '1901-12-27'),
    `death_date` = COALESCE(`death_date`, '1992-05-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '德意志国、美国、魏瑪共和国、德意志帝国、纳粹德国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '德裔美国演员兼歌手。')
WHERE `id` = 495;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1903-04-15'),
    `death_date` = COALESCE(`death_date`, '1983-05-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '约翰·威廉姆斯是来自英国的男艺人，职业包括编剧、舞台演员、作曲家、演员，出生于1903 年 4 月 15 日，于1983 年 5 月 5 日去世。英文资料简介：English actor (1903–1983)。')
WHERE `id` = 496;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-10-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '古巴、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 497;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1952-11-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员。')
WHERE `id` = 498;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1949-12-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 499;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-08-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 500;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1963-10-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor and filmmaker。')
WHERE `id` = 501;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2000-12-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '中华人民共和国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员。')
WHERE `id` = 502;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2001-08-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '中华人民共和国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 503;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jackie Chan'),
    `birth_date` = COALESCE(`birth_date`, '1954-04-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英属香港、中华人民共和国、美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '香港武打演员和歌手。')
WHERE `id` = 504;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1996-06-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '中华人民共和国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '於韓國發展的中國籍藝人。')
WHERE `id` = 505;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1958-02-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英属香港、中华人民共和国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '香港演员。')
WHERE `id` = 506;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1997-05-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '中华人民共和国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国电视男演员。')
WHERE `id` = 507;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-03-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 508;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-11-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國男歌手。')
WHERE `id` = 509;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Steven Yeun'),
    `birth_date` = COALESCE(`birth_date`, '1983-12-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'South Korean-American actor。')
WHERE `id` = 510;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-11-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'actor。')
WHERE `id` = 511;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1996-05-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '罗曼·萨拉戈萨是来自海外的男艺人，职业包括电影演员、演员、配音员、电影制片人，出生于1996 年 5 月 8 日。英文资料简介：American actor (born 1996)。')
WHERE `id` = 512;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-10-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'former American voice actress。')
WHERE `id` = 513;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1930-06-29'),
    `death_date` = COALESCE(`death_date`, '2006-11-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '小田切美喜是日本女演員，出生于1930 年 6 月 29 日，于2006 年 11 月 28 日去世。')
WHERE `id` = 514;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1907-01-10'),
    `death_date` = COALESCE(`death_date`, '1959-09-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日守新一是日本演員，出生于1907 年 1 月 10 日，于1959 年 9 月 12 日去世。')
WHERE `id` = 515;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '田中春男是日本演員。')
WHERE `id` = 516;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1923-03-27'),
    `death_date` = COALESCE(`death_date`, '1995-01-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '金子信雄是来自日本的男艺人，职业包括演员，出生于1923 年 3 月 27 日，于1995 年 1 月 20 日去世。英文资料简介：actor。')
WHERE `id` = 517;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1998-01-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '坂田将吾是日本男性配音員，出生于1998 年 1 月 23 日。')
WHERE `id` = 518;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1998-11-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '户谷菊之介是日本男性配音員，出生于1998 年 11 月 30 日。')
WHERE `id` = 519;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1999-12-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '楠木灯是日本女聲優，出生于1999 年 12 月 22 日。')
WHERE `id` = 520;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-07-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '菲鲁兹·蓝是日本女性配音員，出生于1993 年 7 月 6 日。')
WHERE `id` = 521;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1906-01-02'),
    `death_date` = COALESCE(`death_date`, '1973-07-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '三岛雅夫是来自日本的男艺人，职业包括演员，出生于1906 年 1 月 2 日，于1973 年 7 月 18 日去世。英文资料简介：Japanese actor (1906-1973)。')
WHERE `id` = 522;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1930-10-15'),
    `death_date` = COALESCE(`death_date`, '2004-04-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本、大日本帝国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese actor and seiyū。')
WHERE `id` = 523;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1922-07-17'),
    `death_date` = COALESCE(`death_date`, '2006-09-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本、大日本帝国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本演員（1922—2006）。')
WHERE `id` = 524;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1941-01-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese actress (b. 1941)。')
WHERE `id` = 525;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1935-01-29'),
    `death_date` = COALESCE(`death_date`, '2022-07-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '石滨朗是来自日本的男艺人，职业包括演员、电影演员，出生于1935 年 1 月 29 日，于2022 年 7 月 26 日去世。英文资料简介：Japanese actor (1935−2022)。')
WHERE `id` = 526;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1994-01-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '佐仓绫音是日本女性配音員，出生于1994 年 1 月 29 日。')
WHERE `id` = 527;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-08-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '内山昂辉是日本男性配音員，出生于1990 年 8 月 16 日。')
WHERE `id` = 528;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-05-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '山本兼平是日本男性配音員，出生于1977 年 5 月 9 日。')
WHERE `id` = 529;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '泽田泉是日本女性配音員。')
WHERE `id` = 530;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-01-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Japanese actor and voice actor。')
WHERE `id` = 531;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-10-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '巴西女演员。')
WHERE `id` = 532;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1957-10-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '巴西的演员。')
WHERE `id` = 533;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '罗杰里奥·卡尔多索是巴西的演员。')
WHERE `id` = 534;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Fernanda Montenegro'),
    `birth_date` = COALESCE(`birth_date`, '1929-10-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Brazilian actress and writer。')
WHERE `id` = 535;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1972-12-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '巴西'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '巴西男演员。')
WHERE `id` = 536;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-07-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'actor。')
WHERE `id` = 537;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-09-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress, writer and director。')
WHERE `id` = 539;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-03-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Toby Sandeman是来自英国的男艺人，职业包括演艺工作者，出生于1988 年 3 月 2 日。英文资料简介：English actor, model, and sprinter。')
WHERE `id` = 540;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1994-11-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 541;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1995-03-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '尼克·罗宾森是美國演員，出生于1995 年 3 月 22 日。')
WHERE `id` = 542;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-04-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、哥斯达黎加'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員和舞者。')
WHERE `id` = 543;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1997-03-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (born 1997)。')
WHERE `id` = 544;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-08-29'),
    `death_date` = COALESCE(`death_date`, '2024-10-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国男歌手和词曲作家。')
WHERE `id` = 545;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-12-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国歌手、词曲作家。')
WHERE `id` = 546;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-10-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English television personality, businessman, producer, record executive。')
WHERE `id` = 547;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Harry Styles'),
    `birth_date` = COALESCE(`birth_date`, '1994-02-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國歌手。')
WHERE `id` = 548;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Niall Horan'),
    `birth_date` = COALESCE(`birth_date`, '1993-09-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '爱尔兰'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Irish singer-songwriter。')
WHERE `id` = 549;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Zayn Malik'),
    `birth_date` = COALESCE(`birth_date`, '1993-01-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English singer。')
WHERE `id` = 550;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Neve Campbell'),
    `birth_date` = COALESCE(`birth_date`, '1973-10-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '加拿大'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '加拿大女演員。')
WHERE `id` = 551;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Sabrina Carpenter'),
    `birth_date` = COALESCE(`birth_date`, '1999-05-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國歌手、詞曲作家及演員。')
WHERE `id` = 552;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-09-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 553;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1998-09-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'NON_BINARY'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor and musician。')
WHERE `id` = 554;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-12-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1979)。')
WHERE `id` = 555;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1997-02-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國女演員。')
WHERE `id` = 556;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-08-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Mexican actor and former singer (born 1983)。')
WHERE `id` = 557;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1994-09-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '墨西哥演員。')
WHERE `id` = 558;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '墨西哥演員。')
WHERE `id` = 560;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1977-12-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '严志媛是韓國女演員，出生于1977 年 12 月 25 日。')
WHERE `id` = 562;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2006-03-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韩国女演员。')
WHERE `id` = 563;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-03-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '韩国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '罗美兰是韓國女演員，出生于1975 年 3 月 6 日。')
WHERE `id` = 564;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-05-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國男演員。')
WHERE `id` = 565;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-12-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國女演員。')
WHERE `id` = 566;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-07-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '韓國男演員。')
WHERE `id` = 567;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1975-04-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 568;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-01-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Estelle是来自英国的女艺人，职业包括演员、模特儿、音乐制作人、创作歌手，出生于1980 年 1 月 18 日。英文资料简介：British musician (born 1980)。')
WHERE `id` = 569;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-06-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American singer-actor。')
WHERE `id` = 570;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1969-02-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American comedian。')
WHERE `id` = 571;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1997-10-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 572;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-11-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国、大韩民国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American voice actress。')
WHERE `id` = 573;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1913-07-27'),
    `death_date` = COALESCE(`death_date`, '1998-03-13'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian film actor and director (1913-1998)。')
WHERE `id` = 574;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1926-02-03'),
    `death_date` = COALESCE(`death_date`, '1999-02-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian film actress (1926–1999)。')
WHERE `id` = 575;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1925-12-22'),
    `death_date` = COALESCE(`death_date`, '2014-08-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italien actress (1925–2014)。')
WHERE `id` = 576;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1945-04-03'),
    `death_date` = COALESCE(`death_date`, '2022-04-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国、比利时、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'French-Belgian actress and singer (1945–2022)。')
WHERE `id` = 577;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Jean-Louis Trintignant'),
    `birth_date` = COALESCE(`birth_date`, '1930-12-11'),
    `death_date` = COALESCE(`death_date`, '2022-06-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '法国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '法國演員。')
WHERE `id` = 578;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-02-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Mexican actor。')
WHERE `id` = 581;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-06-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '墨西哥演員。')
WHERE `id` = 582;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-10-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '墨西哥'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '路易斯·阿伯提是墨西哥演員，出生于1981 年 10 月 30 日。')
WHERE `id` = 583;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国女演员。')
WHERE `id` = 584;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-08-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 586;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Vincent Price'),
    `birth_date` = COALESCE(`birth_date`, '1911-05-27'),
    `death_date` = COALESCE(`death_date`, '1993-10-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (1911–1993)。')
WHERE `id` = 587;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1951-12-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American film director and screenwriter。')
WHERE `id` = 588;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Michael Jackson'),
    `birth_date` = COALESCE(`birth_date`, '1958-08-29'),
    `death_date` = COALESCE(`death_date`, '2009-06-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '迈克尔·杰克逊（Michael Jackson）是美国歌手、词曲作者和舞蹈家 (1958—2009)，出生于1958 年 8 月 29 日，于2009 年 6 月 25 日去世。')
WHERE `id` = 589;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1950-05-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '爱尔兰'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '愛爾蘭演員，電影導演，電影製片人，作家，文化大使和有聲讀物解說員。')
WHERE `id` = 591;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-08-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员（1967—）。')
WHERE `id` = 592;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1908-01-08'),
    `death_date` = COALESCE(`death_date`, '1975-04-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'English actor (1908–1975)。')
WHERE `id` = 593;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'David Tennant'),
    `birth_date` = COALESCE(`birth_date`, '1971-04-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '蘇格蘭演員。')
WHERE `id` = 594;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-09-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员、前歌手。')
WHERE `id` = 595;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-04-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress。')
WHERE `id` = 596;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'John Hurt'),
    `birth_date` = COALESCE(`birth_date`, '1940-01-22'),
    `death_date` = COALESCE(`death_date`, '2017-01-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国演员 (1940–2017)。')
WHERE `id` = 597;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Matt Smith'),
    `birth_date` = COALESCE(`birth_date`, '1982-10-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國男演員。')
WHERE `id` = 598;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2003-03-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '日本女演員、模特兒。')
WHERE `id` = 601;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2000-12-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '河合优实是日本女演員，出生于2000 年 12 月 19 日。')
WHERE `id` = 602;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '日本'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '齐藤阳一郎是日本演員。')
WHERE `id` = 604;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'David Carlyle是来自海外的男艺人，职业包括电视演员、演员。英文资料简介：Scottish actor。')
WHERE `id` = 605;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-11-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '蘇格蘭男演員。')
WHERE `id` = 607;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-07-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress。')
WHERE `id` = 608;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英國男演員。')
WHERE `id` = 609;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1965-11-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '英国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'British actress。')
WHERE `id` = 610;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1905-11-01'),
    `death_date` = COALESCE(`death_date`, '1990-04-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor and cinema and theatre director (1905-1990)。')
WHERE `id` = 612;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1935-01-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利女演员。')
WHERE `id` = 613;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1921-03-22'),
    `death_date` = COALESCE(`death_date`, '2004-06-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Italian actor, screenwriter, and film director (1921–2004)。')
WHERE `id` = 614;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1937-01-14'),
    `death_date` = COALESCE(`death_date`, '1985-10-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利王国、意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利演员。')
WHERE `id` = 615;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1946-06-05'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '意大利'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '意大利女演员。')
WHERE `id` = 616;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-11-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 617;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress。')
WHERE `id` = 618;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-05-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 619;

UPDATE `actors` SET
    `original_name` = COALESCE(NULLIF(TRIM(`original_name`), ''), 'Milla Jovovich'),
    `birth_date` = COALESCE(`birth_date`, '1975-12-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actress (born 1975)。')
WHERE `id` = 620;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-10-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '迈克尔·斯塔尔-大卫是美国演员，出生于1982 年 10 月 28 日。')
WHERE `id` = 621;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1959-03-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `country_region` = COALESCE(NULLIF(TRIM(`country_region`), ''), '美国'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国演员。')
WHERE `id` = 622;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国香港创作女歌手。')
WHERE `id` = 623;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '华语流行乐男歌手、音乐人、演员、导演、编剧。')
WHERE `id` = 624;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '新加坡歌手。')
WHERE `id` = 625;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台湾歌手、词曲作家、演员。')
WHERE `id` = 626;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '香港歌手、演员。')
WHERE `id` = 627;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆歌手。')
WHERE `id` = 628;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '华语创作歌手。')
WHERE `id` = 629;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女歌手。')
WHERE `id` = 630;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国歌手。')
WHERE `id` = 631;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '华语流行音乐女歌手。')
WHERE `id` = 632;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男歌手。')
WHERE `id` = 633;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男歌手。')
WHERE `id` = 634;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國大陸男歌手。')
WHERE `id` = 635;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-02-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员。')
WHERE `id` = 636;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-05-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 637;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-09-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 638;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 639;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员 (1962- )。')
WHERE `id` = 640;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1960-04-18'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员。')
WHERE `id` = 641;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-09-20'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员、歌手。')
WHERE `id` = 642;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-06-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 643;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國大陸女演員。')
WHERE `id` = 644;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-04-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 645;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1933-09-16'),
    `death_date` = COALESCE(`death_date`, '2026-09-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员（1933-2026）。')
WHERE `id` = 646;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-07-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 647;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-10-21'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '臺灣男演員。')
WHERE `id` = 649;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-07-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '演员。')
WHERE `id` = 650;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-12-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 651;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-08-24'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员。')
WHERE `id` = 652;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-09-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 653;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1955-04-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 654;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-10-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 655;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1996-02-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国相声、影视演员。')
WHERE `id` = 656;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-01-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台灣女演員。')
WHERE `id` = 657;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1996-08-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台灣男演員、模特兒。')
WHERE `id` = 659;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-02-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台湾演员。')
WHERE `id` = 662;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1962-09-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆影视、喜剧男演员。')
WHERE `id` = 663;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 664;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 665;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2000-04-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆女演员。')
WHERE `id` = 666;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1992-12-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 668;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-06-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 669;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-05-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男演员。')
WHERE `id` = 670;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1964-05-04'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆女演员 (1964- )。')
WHERE `id` = 671;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-02-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國女演員。')
WHERE `id` = 672;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Chinese actor。')
WHERE `id` = 673;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 674;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-09-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國女演員。')
WHERE `id` = 675;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1970-06-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 676;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1973-09-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '香港女演員。')
WHERE `id` = 677;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-05-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 678;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-11-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 679;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1973-02-12'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 681;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2006-02-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 682;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2005-08-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國男演員。')
WHERE `id` = 683;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2010-07-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆女演员。')
WHERE `id` = 684;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-08-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美籍华人女演员。')
WHERE `id` = 685;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-10-19'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國內地男演員。')
WHERE `id` = 686;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1992-01-25'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Chinese actress。')
WHERE `id` = 687;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆女演员。')
WHERE `id` = 689;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 690;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1968-02-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男歌手。')
WHERE `id` = 691;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-07-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女歌手。')
WHERE `id` = 692;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-07-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '馬來西亞創作歌手。')
WHERE `id` = 694;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-08-06'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台湾男歌手。')
WHERE `id` = 695;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-05-02'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台灣歌手。')
WHERE `id` = 696;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-04-10'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台灣饒舌歌手。')
WHERE `id` = 697;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1967-11-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女歌手。')
WHERE `id` = 698;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1961-07-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台湾歌手。')
WHERE `id` = 699;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-05-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '音乐家，华语流行音乐创作歌手、演员。')
WHERE `id` = 700;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1981-03-16'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '浙江電視主持人。')
WHERE `id` = 701;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-03-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '华语流行乐女歌手、影视演员，S.H.E成员。')
WHERE `id` = 702;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1987-03-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台湾男歌手。')
WHERE `id` = 703;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国歌手。')
WHERE `id` = 705;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1971-06-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国歌手。')
WHERE `id` = 706;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-10-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国喜剧演员。')
WHERE `id` = 707;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-04-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆女演员、导演。')
WHERE `id` = 708;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1997-09-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國大陸女演員。')
WHERE `id` = 709;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1980-08-29'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '香港歌手及演员。')
WHERE `id` = 711;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-06-14'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國鋼琴家。')
WHERE `id` = 712;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-04-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国主持人。')
WHERE `id` = 714;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1983-09-22'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '前中国湖南卫视节目主持人。')
WHERE `id` = 715;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1988-06-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '臺灣女歌手、女演員、模特兒。')
WHERE `id` = 717;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-08-31'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国男歌手。')
WHERE `id` = 718;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-04-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國大陸主持人。')
WHERE `id` = 719;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-08-26'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國男演員、歌手。')
WHERE `id` = 720;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 721;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1985-11-09'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國男演員。')
WHERE `id` = 723;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1986-04-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 724;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 726;

UPDATE `actors` SET
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国演员。')
WHERE `id` = 728;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1979-07-30'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台湾艺人。')
WHERE `id` = 729;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1974-11-27'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國演員。')
WHERE `id` = 730;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1991-10-07'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國大陸男歌手、韓國男團EXO成員。')
WHERE `id` = 731;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1976-03-23'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国中央电视台节目主持人。')
WHERE `id` = 732;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1993-10-15'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国大陆男演员。')
WHERE `id` = 733;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-08-11'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '台灣女藝人。')
WHERE `id` = 734;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1982-10-28'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国女演员。')
WHERE `id` = 735;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1978-11-01'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中國演員。')
WHERE `id` = 736;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '2000-11-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '2000生于中国重庆的歌手和演员。')
WHERE `id` = 737;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1989-09-17'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '中国创作男歌手、音乐制作人。')
WHERE `id` = 738;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1990-01-03'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'FEMALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '歌手。')
WHERE `id` = 739;

UPDATE `actors` SET
    `birth_date` = COALESCE(`birth_date`, '1995-06-08'),
    `gender` = COALESCE(NULLIF(TRIM(`gender`), ''), 'MALE'),
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'Chinese singer。')
WHERE `id` = 740;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美国智利裔男演员。')
WHERE `id` = 741;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), 'American actor (born 1969)。')
WHERE `id` = 742;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國男演員。')
WHERE `id` = 743;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员。')
WHERE `id` = 744;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '英国女演员。')
WHERE `id` = 745;

UPDATE `actors` SET
    `biography` = COALESCE(NULLIF(TRIM(`biography`), ''), '美國演員。')
WHERE `id` = 746;
