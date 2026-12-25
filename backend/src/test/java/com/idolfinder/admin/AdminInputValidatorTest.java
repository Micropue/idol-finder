package com.idolfinder.admin;

import org.junit.jupiter.api.Test;

import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;

class AdminInputValidatorTest {
    @Test
    void acceptsAnyPublicHttpsImageUrl() {
        assertThat(AdminInputValidator.optionalHttpsUrl(
                "https://cdn.example.com/images/poster.webp?size=large#cover",
                "图片地址"
        )).isEqualTo("https://cdn.example.com/images/poster.webp?size=large#cover");
        assertThat(AdminInputValidator.optionalHttpsUrl(
                "  https://img.example.cn/a/b.jpg  ",
                "图片地址"
        )).isEqualTo("https://img.example.cn/a/b.jpg");
        assertThat(AdminInputValidator.optionalHttpsUrl(
                "https://例子.测试/海报.jpg",
                "图片地址"
        )).isEqualTo("https://xn--fsqu00a.xn--0zwm56d/%E6%B5%B7%E6%8A%A5.jpg");
        assertThat(AdminInputValidator.optionalHttpsUrl(
                "https://[2606:4700:4700::1111]/cover.png",
                "图片地址"
        )).isEqualTo("https://[2606:4700:4700::1111]/cover.png");
        assertThat(AdminInputValidator.optionalHttpsUrl("   ", "图片地址")).isNull();
    }

    @Test
    void rejectsUnsafeOrNonPublicImageUrls() {
        for (String value : List.of(
                "http://cdn.example.com/poster.jpg",
                "javascript:alert(1)",
                "https://user:example@cdn.example.com/poster.jpg",
                "https://localhost/poster.jpg",
                "https://foo.local/poster.jpg",
                "https://intranet/poster.jpg",
                "https://127.0.0.1/poster.jpg",
                "https://0x7f000001/poster.jpg",
                "https://2130706433/poster.jpg",
                "https://10.0.0.5/poster.jpg",
                "https://172.16.0.8/poster.jpg",
                "https://192.168.1.20/poster.jpg",
                "https://169.254.169.254/latest/meta-data",
                "https://[::1]/poster.jpg",
                "https://[::ffff:127.0.0.1]/poster.jpg",
                "https://[fe80::1]/poster.jpg",
                "https://[fd00::1]/poster.jpg",
                "https://[2001:db8::1]/poster.jpg",
                "https://cdn.example.com:8443/poster.jpg",
                "https://cdn.example.com/poster with space.jpg"
        )) {
            assertThatThrownBy(() -> AdminInputValidator.optionalHttpsUrl(value, "图片地址"))
                    .as(value)
                    .isInstanceOf(AdminException.class);
        }
    }
}
