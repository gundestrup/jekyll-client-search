(function () {
    "use strict";

    /**
     * ClientSearch shared utilities — used by the base runtime and the
     * dropdown runtime to normalize search index entries into a uniform
     * document format.
     *
     * Loaded before client-search-base.js and client-search-dropdown.js.
     * Exposes window.ClientSearchShared.normalize(entry) and .label(key, count).
     */

    var CORE_FIELDS = [
        "id", "title", "url", "excerpt", "content",
        "categories", "tags", "categoriesText", "tagsText",
        "date", "date_timestamp", "embedding"
    ];

    // A copy of the English texts in locales/en.yml, for pages without a
    // generated config. Other languages arrive in clientSearchConfig.labels.
    var LABELS = {
        read_more: "Read more",
        result: "{count} result",
        results: "{count} results",
        no_results: "No articles found.",
        prompt: "Search articles by title, text, category, or tag.",
        min_chars: "Type at least {count} characters.",
        waiting: "Waiting to search…",
        searching: "Searching…",
        loading: "Loading search index…",
        unavailable: "Search is temporarily unavailable.",
        contacting: "Contacting semantic search…",
        loading_model: "Loading semantic model…",
        embedding_query: "Embedding query…"
    };

    // The set for the page's language (<html lang>); "da-DK" also finds "da".
    function labelSet(sets) {
        var parts = document.documentElement.lang.toLowerCase().split(/[-_]/);
        for (; parts.length > 0; parts.pop()) {
            var set = sets[parts.join("-")];
            if (set) {
                return set;
            }
        }
        return sets[""];
    }

    /**
     * Text for the page's language, then the site default, then English.
     * "{count}" is replaced by count.
     */
    function label(key, count) {
        var set = labelSet(window.clientSearchConfig?.labels || {});
        return (set?.[key] || LABELS[key]).replace("{count}", String(count));
    }

    function normalize(entry) {
        var id = entry.id || entry.url;
        if (!id) {
            return null;
        }
        var categories = Array.isArray(entry.categories) ? entry.categories : [];
        var tags = Array.isArray(entry.tags) ? entry.tags : [];
        var normalized = {
            id: id,
            title: entry.title || "Untitled",
            url: entry.url || "#",
            excerpt: entry.excerpt || "",
            content: entry.content || "",
            date: entry.date || "",
            date_timestamp: Number(entry.date_timestamp) || 0,
            categories: categories,
            tags: tags,
            categoriesText: categories.join(" "),
            tagsText: tags.join(" ")
        };
        if (entry.source) {
            normalized.source = entry.source;
        }
        if (Array.isArray(entry.embedding) && entry.embedding.length > 0) {
            normalized.embedding = entry.embedding;
        }
        Object.keys(entry).forEach(function (key) {
            if (CORE_FIELDS.indexOf(key) === -1 && key !== "source" && !(key in normalized)) {
                var value = entry[key];
                if (value !== null && value !== undefined && value !== "") {
                    normalized[key] = value;
                }
            }
        });
        return normalized;
    }

    window.ClientSearchShared = { normalize: normalize, coreFields: CORE_FIELDS, label };
})();
