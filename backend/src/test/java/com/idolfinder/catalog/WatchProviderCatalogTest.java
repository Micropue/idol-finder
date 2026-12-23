package com.idolfinder.catalog;

import org.junit.jupiter.api.Test;

import java.util.List;
import java.util.Set;

import static org.assertj.core.api.Assertions.assertThat;

class WatchProviderCatalogTest {
    @Test
    void acceptsAllConfiguredProvidersAndNormalizesTheirMetadata() {
        record ProviderCase(
                String code,
                String name,
                String url,
                String resourceType,
                String region
        ) {
        }

        List<ProviderCase> providers = List.of(
                new ProviderCase(
                        "IQIYI", "爱奇艺", "https://www.iqiyi.com/", "STREAM", "中国大陆"),
                new ProviderCase(
                        "TENCENT_VIDEO", "腾讯视频", "https://v.qq.com/", "STREAM", "中国大陆"),
                new ProviderCase(
                        "YOUKU", "优酷", "https://www.youku.com/", "STREAM", "中国大陆"),
                new ProviderCase(
                        "MGTV", "芒果TV", "https://www.mgtv.com/", "STREAM", "中国大陆"),
                new ProviderCase(
                        "ATLANTIC", "Atlantic", "https://atlantic.bz/", "SOURCE_SEARCH", "全球"),
                new ProviderCase(
                        "BILIBILI", "哔哩哔哩", "https://www.bilibili.com/", "STREAM", "中国大陆"),
                new ProviderCase(
                        "QQ_MUSIC", "QQ音乐", "https://y.qq.com/", "LISTEN", "中国大陆"),
                new ProviderCase(
                        "NETEASE_MUSIC", "网易云音乐", "https://music.163.com/", "LISTEN", "中国大陆")
        );

        for (ProviderCase provider : providers) {
            assertThat(WatchProviderCatalog.sanitize(
                    " " + provider.code().toLowerCase() + " ",
                    provider.url(),
                    " " + provider.resourceType().toLowerCase() + " ",
                    " " + provider.region() + " "
            )).contains(new ViewingSource(
                    provider.name(),
                    provider.code(),
                    provider.url(),
                    provider.resourceType(),
                    provider.region()
            ));
        }
    }

    @Test
    void acceptsAllAllowedResourceTypesAndExactOrSubdomainHosts() {
        for (String resourceType : List.of(
                "STREAM", "RENT", "BUY", "SEARCH", "LISTEN", "SOURCE_SEARCH")) {
            assertThat(WatchProviderCatalog.sanitize(
                    "IQIYI",
                    "https://iqiyi.com/album/123",
                    resourceType.toLowerCase(),
                    "中国大陆"
            )).isPresent();
        }
        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                "HTTPS://V.QQ.COM:443/x/cover/demo.html",
                "SEARCH",
                "中国大陆"
        )).contains(new ViewingSource(
                "腾讯视频",
                "TENCENT_VIDEO",
                "https://v.qq.com/x/cover/demo.html",
                "SEARCH",
                "中国大陆"
        ));
        assertThat(WatchProviderCatalog.sanitize(
                "BILIBILI",
                "https://search.bilibili.com/all?keyword=demo",
                "STREAM",
                "中国大陆"
        )).isPresent();
        assertThat(WatchProviderCatalog.sanitize(
                "atlantic",
                "https://atlantic.bz/search?q=demo",
                "source_search",
                "全球"
        )).contains(new ViewingSource(
                "Atlantic",
                "ATLANTIC",
                "https://atlantic.bz/search?q=demo",
                "SOURCE_SEARCH",
                "全球"
        ));
    }

    @Test
    void normalizesChineseUrlsToAsciiWithoutDoubleEncodingExistingEscapes() {
        assertThat(WatchProviderCatalog.sanitize(
                "IQIYI",
                "  https://www.iqiyi.com/search?q=星际穿越  ",
                "SEARCH",
                "中国大陆"
        )).contains(new ViewingSource(
                "爱奇艺",
                "IQIYI",
                "https://www.iqiyi.com/search?q=%E6%98%9F%E9%99%85%E7%A9%BF%E8%B6%8A",
                "SEARCH",
                "中国大陆"
        ));
        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                "https://v.qq.com/x/search/?q=%E6%98%9F%E9%99%85%E7%A9%BF%E8%B6%8A&from=search",
                "SEARCH",
                "中国大陆"
        )).contains(new ViewingSource(
                "腾讯视频",
                "TENCENT_VIDEO",
                "https://v.qq.com/x/search/?q=%E6%98%9F%E9%99%85%E7%A9%BF%E8%B6%8A&from=search",
                "SEARCH",
                "中国大陆"
        ));
        assertThat(WatchProviderCatalog.sanitize(
                "ATLANTIC",
                "https://atlantic.bz/search?q=星际穿越",
                "SOURCE_SEARCH",
                "全球"
        )).contains(new ViewingSource(
                "Atlantic",
                "ATLANTIC",
                "https://atlantic.bz/search?q=%E6%98%9F%E9%99%85%E7%A9%BF%E8%B6%8A",
                "SOURCE_SEARCH",
                "全球"
        ));
        assertThat(WatchProviderCatalog.normalizeHttpsUrl(
                "https://cdn.example.com/路径/作品?q=中文",
                Set.of("example.com")
        )).contains(
                "https://cdn.example.com/%E8%B7%AF%E5%BE%84/%E4%BD%9C%E5%93%81"
                        + "?q=%E4%B8%AD%E6%96%87"
        );
    }

    @Test
    void rejectsUnsafeSchemesUserInfoHostsPortsAndMalformedUrls() {
        List<String> rejectedUrls = List.of(
                "http://v.qq.com/x",
                "javascript:alert(1)",
                "data:text/html,<script>alert(1)</script>",
                "file:///etc/passwd",
                "ftp://v.qq.com/x",
                "//v.qq.com/x",
                "https:evil.com/x",
                "https://user:pass@v.qq.com/x",
                "https://@v.qq.com/x",
                "https://v.qq.com@evil.com/x",
                "https://v.qq.com.evil.com/x",
                "https://evilv.qq.com/x",
                "https://qq.com/x",
                "https://evil.com/?next=https://v.qq.com/x",
                "https://v.qq.com:8443/x",
                "https://v.qq.com:abc/x",
                "https://v.qq.com\\@evil.com/x",
                "https://v.qq.com/path with space",
                "https://v.qq.com/%ZZ",
                "https://v.qq.com/%0Aheader",
                "https://v.qq.com/%00null",
                "https://v.qq.com/a\nb"
        );

        for (String url : rejectedUrls) {
            assertThat(WatchProviderCatalog.sanitize(
                    "TENCENT_VIDEO",
                    url,
                    "STREAM",
                    "中国大陆"
            )).as(url).isEmpty();
        }
        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                "https://v.qq.com/ok#top",
                "STREAM",
                "中国大陆"
        )).isPresent();
    }

    @Test
    void rejectsMismatchedProviderHostsUnknownCodesAndInvalidMetadata() {
        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                "https://www.iqiyi.com/v_demo.html",
                "STREAM",
                "中国大陆"
        )).isEmpty();
        assertThat(WatchProviderCatalog.sanitize(
                "UNKNOWN",
                "https://www.iqiyi.com/v_demo.html",
                "STREAM",
                "中国大陆"
        )).isEmpty();
        assertThat(WatchProviderCatalog.sanitize(
                "IQIYI",
                "https://www.iqiyi.com/v_demo.html",
                "DOWNLOAD",
                "中国大陆"
        )).isEmpty();
        assertThat(WatchProviderCatalog.sanitize(
                "IQIYI",
                "https://www.iqiyi.com/v_demo.html",
                "STREAM",
                ""
        )).isEmpty();
        assertThat(WatchProviderCatalog.sanitize(
                "IQIYI",
                "https://www.iqiyi.com/v_demo.html",
                "STREAM",
                "中国\n大陆"
        )).isEmpty();
        assertThat(WatchProviderCatalog.sanitize(
                null,
                null,
                null,
                null
        )).isEmpty();
    }

    @Test
    void enforcesUrlLengthAfterAsciiNormalization() {
        String prefix = "https://v.qq.com/";
        String maximumLengthUrl = prefix + "a".repeat(2048 - prefix.length());
        String tooLongUrl = maximumLengthUrl + "a";

        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                maximumLengthUrl,
                "STREAM",
                "中国大陆"
        )).isPresent();
        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                tooLongUrl,
                "STREAM",
                "中国大陆"
        )).isEmpty();

        String expandedByEncoding = prefix + "星".repeat(700);
        assertThat(expandedByEncoding.length()).isLessThan(2048);
        assertThat(WatchProviderCatalog.sanitize(
                "TENCENT_VIDEO",
                expandedByEncoding,
                "STREAM",
                "中国大陆"
        )).isEmpty();
    }
}
