package com.idolfinder.catalog;

public record ViewingSource(
        String platformName,
        String platformKey,
        String watchUrl,
        String resourceType,
        String region
) {
}
