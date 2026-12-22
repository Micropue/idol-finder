package com.idolfinder.search;

public interface SearchRepository {
    SearchResponse search(String query, SearchScope scope, int page, int pageSize);
}
