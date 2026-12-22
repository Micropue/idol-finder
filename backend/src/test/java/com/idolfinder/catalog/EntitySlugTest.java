package com.idolfinder.catalog;

import org.junit.jupiter.api.Test;

import java.util.OptionalLong;

import static org.assertj.core.api.Assertions.assertThat;

class EntitySlugTest {
    @Test
    void movieSlugContainsIdDisplayTitleAndOriginalTitle() {
        assertThat(EntitySlug.movie(1L, "星际穿越", "Interstellar"))
                .isEqualTo("1-星际穿越-interstellar");
        assertThat(EntitySlug.movie(83L, "新世纪福音战士剧场版：Air／真心为你", "新世紀エヴァンゲリオン劇場版 Air／まごころを、君に"))
                .isEqualTo("83-新世纪福音战士剧场版-air-真心为你-新世紀エヴァンゲリオン劇場版-air-まごころを-君に");
    }

    @Test
    void actorSlugContainsIdNameAndOriginalNameWhenAvailable() {
        assertThat(EntitySlug.actor(1L, "莱昂纳多·迪卡普里奥", "Leonardo DiCaprio"))
                .isEqualTo("1-莱昂纳多-迪卡普里奥-leonardo-dicaprio");
        assertThat(EntitySlug.actor(31L, "罗伯特·德尼罗", null))
                .isEqualTo("31-罗伯特-德尼罗");
    }

    @Test
    void slugDeduplicatesIdenticalNamesAndKeepsUnicodeLetters() {
        assertThat(EntitySlug.movie(9L, "切腹", "切腹"))
                .isEqualTo("9-切腹");
        assertThat(EntitySlug.movie(13L, "寄生虫", "기생충"))
                .isEqualTo("13-寄生虫-기생충");
        assertThat(EntitySlug.slugify("  Amélie   &  Léon  "))
                .isEqualTo("amélie-léon");
    }

    @Test
    void parseIdReadsLeadingPositiveNumber() {
        assertThat(EntitySlug.parseId("1-星际穿越-interstellar")).isEqualTo(OptionalLong.of(1L));
        assertThat(EntitySlug.parseId("31-罗伯特-德尼罗")).isEqualTo(OptionalLong.of(31L));
        assertThat(EntitySlug.parseId("42")).isEqualTo(OptionalLong.of(42L));
        assertThat(EntitySlug.parseId("0-星际穿越")).isEmpty();
        assertThat(EntitySlug.parseId("not-a-slug")).isEmpty();
        assertThat(EntitySlug.parseId("12abc-name")).isEmpty();
        assertThat(EntitySlug.parseId("")).isEmpty();
        assertThat(EntitySlug.parseId(null)).isEmpty();
    }
}
