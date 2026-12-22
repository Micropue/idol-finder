package com.idolfinder.search;

import java.util.List;

public record SearchResponse(
        String query,
        int page,
        int pageSize,
        long total,
        int totalPages,
        List<SearchItem> items
) {
}
