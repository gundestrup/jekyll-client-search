(function () {
    "use strict";

    /**
     * ClientSearch base runtime — engine-agnostic shell.
     *
     * Owns the uniform query model and the two-stage search strategy:
     *   1. Exact AND search with prefix matching.
     *   2. Fuzzy OR fallback when AND yields no results.
     *
     * The search engine itself is supplied by an adapter that translates
     * the uniform query into the engine's native format and translates
     * results back. The adapter interface is:
     *
     *   adapter.name        — string identifier
     *   adapter.available() — returns true when the engine library is loaded
     *   adapter.buildIndex(documents) — returns an engine-specific index
     *   adapter.search(index, query, options) — translates the uniform
     *       query { combineWith: "AND"|"OR", fuzzy: bool, prefix: bool }
     *       into the engine's native call and returns [{ ref, score }] or a
     *       Promise of that array in descending score order
     *
     * This keeps the invocation contract and rendering uniform across adapters.
     */
    window.ClientSearch = {
        run: function (adapter) {
            var options = Object.assign({
                form: "#search-form",
                input: "#search-query",
                status: "#search-status",
                results: "#search-results",
                sortControl: "#search-sort",
                sort: "relevance",
                indexUrl: window.searchIndexUrl
            }, window.clientSearchConfig || {});
            options.liveSearch = Object.assign({
                enabled: false,
                minChars: 2,
                debounceMs: 150,
                updateUrl: true
            }, options.liveSearch || {});

            var form = document.querySelector(options.form);
            var input = document.querySelector(options.input);
            var status = document.querySelector(options.status);
            var results = document.querySelector(options.results);
            var index = null;
            var documentsById = new Map();
            var liveSearchTimer = null;
            var renderVersion = 0;
            var activeStatusVersion = 0;

            if (!form || !input || !status || !results || !options.indexUrl) {
                return;
            }
            var label = window.ClientSearchShared.label;
            if (!adapter.available()) {
                status.textContent = label("unavailable");
                return;
            }

            var normalize = window.ClientSearchShared.normalize;
            var coreFields = window.ClientSearchShared.coreFields;

            function buildIndex(data) {
                if (!Array.isArray(data)) {
                    throw new TypeError("Search index must be an array");
                }

                var documents = data.map(function (entry) { return normalize(entry); }).filter(Boolean);
                documentsById = new Map(documents.map(function (entry) {
                    return [entry.id, entry];
                }));
                index = adapter.buildIndex(documents);
            }

            async function search(query) {
                if (!index) {
                    return [];
                }
                var exact = await adapter.search(index, query, {
                    combineWith: "AND",
                    fuzzy: false,
                    prefix: true
                });
                if (exact.length > 0) {
                    return exact;
                }
                return await adapter.search(index, query, {
                    combineWith: "OR",
                    fuzzy: true,
                    prefix: true
                });
            }

            function safeUrl(value) {
                if (value === "#") {
                    return "#";
                }
                try {
                    var url = new URL(value, window.location.origin);
                    if (url.origin === window.location.origin && ["http:", "https:"].includes(url.protocol)) {
                        return url.pathname + url.search + url.hash;
                    }
                } catch (_error) {
                    return "#";
                }
                return "#";
            }

            function resultElement(match) {
                var entry = documentsById.get(match.ref);
                if (!entry) {
                    return null;
                }
                var article = document.createElement("article");
                var heading = document.createElement("h2");
                var titleLink = document.createElement("a");
                var excerpt = document.createElement("p");
                var readMore = document.createElement("a");
                var url = safeUrl(entry.url);

                article.className = "box client-search-result";
                if (entry.source) {
                    article.dataset.source = entry.source;
                }
                if (entry.categories.length) {
                    article.dataset.categories = entry.categories.join(" ");
                }
                if (entry.tags.length) {
                    article.dataset.tags = entry.tags.join(" ");
                }
                Object.keys(entry).forEach(function (key) {
                    if (coreFields.indexOf(key) !== -1 || key === "source") {
                        return;
                    }
                    var value = entry[key];
                    if (typeof value === "string" || typeof value === "number") {
                        article.dataset[toCamelCase(key)] = String(value);
                    }
                });
                heading.className = "title is-4";
                titleLink.href = url;
                titleLink.textContent = entry.title;
                heading.appendChild(titleLink);
                var iconField = options.iconField;
                if (iconField && entry[iconField]) {
                    var icon = document.createElement("img");
                    icon.className = "client-search-result-icon";
                    icon.src = safeUrl(entry[iconField]);
                    icon.alt = entry.file_type || entry.source || "";
                    icon.loading = "lazy";
                    icon.style.width = "1em";
                    icon.style.height = "1em";
                    icon.style.verticalAlign = "middle";
                    icon.style.marginRight = "0.3em";
                    heading.insertBefore(icon, titleLink);
                }
                excerpt.textContent = entry.excerpt;
                readMore.href = url;
                readMore.textContent = label("read_more");
                article.append(heading, excerpt, readMore);
                if (entry.type_label) {
                    var type = document.createElement("p");
                    type.className = "client-search-result-type";
                    type.textContent = entry.type_label;
                    type.style.fontSize = "0.8em";
                    type.style.opacity = "0.7";
                    article.insertBefore(type, excerpt);
                }
                return article;
            }

            function toCamelCase(key) {
                return key.replace(/_([a-z])/g, function (_, char) { return char.toUpperCase(); });
            }

            function sortMatches(matches) {
                var sortControl = document.querySelector(options.sortControl);
                var sortOrder = sortControl ? sortControl.value : options.sort;
                if (sortOrder !== "date") {
                    return matches;
                }
                return matches.slice().sort(function (a, b) {
                    var first = documentsById.get(a.ref);
                    var second = documentsById.get(b.ref);
                    return (second ? second.date_timestamp : 0) - (first ? first.date_timestamp : 0) ||
                        (b.score || 0) - (a.score || 0);
                });
            }

            function updateUrl() {
                var url = new URL(window.location.href);
                if (input.value.trim()) {
                    url.searchParams.set("q", input.value.trim());
                } else {
                    url.searchParams.delete("q");
                }
                window.history.replaceState({}, "", url);
            }

            function showSearchError() {
                status.textContent = label("unavailable");
                results.replaceChildren();
            }

            async function render() {
                var query = input.value.trim();
                var version = ++renderVersion;
                activeStatusVersion = version;
                if (!query) {
                    activeStatusVersion = 0;
                    status.textContent = label("prompt");
                    results.replaceChildren();
                    return;
                }

                status.textContent = label("searching");
                var matches;
                try {
                    matches = await search(query);
                } catch (error) {
                    if (version !== renderVersion) {
                        return;
                    }
                    activeStatusVersion = 0;
                    throw error;
                }
                if (version !== renderVersion) {
                    return;
                }
                activeStatusVersion = 0;
                matches = sortMatches(matches);
                status.textContent = label(matches.length === 1 ? "result" : "results", matches.length);
                if (matches.length === 0) {
                    var empty = document.createElement("div");
                    empty.className = "notification is-info";
                    empty.textContent = label("no_results");
                    results.replaceChildren(empty);
                    return;
                }
                results.replaceChildren.apply(
                    results,
                    matches.map(function (match) { return resultElement(match); }).filter(Boolean)
                );
            }

            function runRender() {
                render().catch(showSearchError);
            }

            function statusText(detail) {
                if (!detail.key) {
                    return detail.message;
                }
                var percent = Number.isFinite(detail.percent) ? " " + detail.percent + "%" : "";
                return label(detail.key) + percent;
            }

            window.addEventListener("client-search:status", function (event) {
                if (activeStatusVersion === renderVersion && event.detail && event.detail.message) {
                    status.textContent = statusText(event.detail);
                }
            });

            input.addEventListener("input", function () {
                renderVersion += 1;
                activeStatusVersion = 0;
                clearTimeout(liveSearchTimer);
                if (!options.liveSearch.enabled || !index) {
                    return;
                }

                var query = input.value.trim();
                if (options.liveSearch.updateUrl) {
                    updateUrl();
                }
                if (!query) {
                    runRender();
                    return;
                }
                if (query.length < options.liveSearch.minChars) {
                    status.textContent = label("min_chars", options.liveSearch.minChars);
                    results.replaceChildren();
                    return;
                }

                status.textContent = label("waiting");
                liveSearchTimer = setTimeout(runRender, options.liveSearch.debounceMs);
            });

            form.addEventListener("submit", function (event) {
                event.preventDefault();
                clearTimeout(liveSearchTimer);
                updateUrl();
                runRender();
            });

            var sortControl = document.querySelector(options.sortControl);
            if (sortControl) {
                sortControl.addEventListener("change", runRender);
            }

            status.textContent = label("loading");
            fetch(options.indexUrl, { headers: { Accept: "application/json" } })
                .then(function (response) {
                    if (!response.ok) {
                        throw new Error("Unable to load search index");
                    }
                    return response.json();
                })
                .then(function (data) {
                    buildIndex(data);
                    input.value = new URLSearchParams(window.location.search).get("q") || "";
                    return render();
                })
                .catch(function () {
                    status.textContent = label("unavailable");
                    results.replaceChildren();
                });
        }
    };
}());
