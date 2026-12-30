# Changelog

## Unreleased

### Changed

- The default CDN address for MiniSearch is now 7.3.0 (was 7.2.0), which fixes
  ranking after documents are discarded or replaced. Sites that set
  `engine_url` or `engine_sri` are not changed by this; with `engine_sri` and no
  `engine_url`, update the hash.

## 0.10.1 — 2026-12-30

### Fixed

- `bundle-audit` gate: `nokogiri` bumped 1.19.7 → 1.20.0 for three
  high-severity GHSAs (GHSA-6hw9-9f4r-6qjx, GHSA-gqcm-cgjr-rj43,
  GHSA-m2m9-x8hc-cr69). Transitive dev-dep; fix is >=1.19.8.

### Changed

- Dev-tooling bumps: `minimatch` 11.0.10 → 11.0.31, npm group (3 updates),
  github-actions group (2 updates). No user-facing changes.

## 0.10.0 — 2026-12-26

### Added

- **The gem's texts in Arabic, Simplified Chinese and Hindi.** Set `lang` to
  `ar`, `zh` or `hi`. A site's own `labels` still win.

### Changed

- Sites and pages in these languages get translated texts instead of the site
  language's or English ones, also for texts missing in their own `labels`.

## 0.9.0 — 2026-12-25

### Added

- **The gem's texts in Spanish, German and French.** Set `lang` to `es`, `de` or
  `fr`. A site's own `labels` still win.

### Changed

- Sites and pages in these languages get translated texts instead of the site
  language's or English ones, also for texts missing in their own `labels`.

## 0.8.2 — 2026-12-25

### Fixed

- Related articles: shared tags and categories are on the line with the date,
  as the README shows, separated by "·". They ran together with the title on
  sites without CSS for them. CSS that expects them directly in
  `.related-article-item` must look in `.related-article-meta` instead.

## 0.8.1 — 2026-12-25

### Fixed

- `{% search_dropdown %}` uses the same HTML ids in every build:
  `cs-dropdown-input-1`, then `-2` for the next one on the page. The numbers could
  change with the site's plugins or templates, and then every page with a dropdown
  changed.

## 0.8.0 — 2026-12-24

### Added

- Danish texts are built in. A site or page with `lang: da` gets them without
  any configuration; `client_search.labels` still overrides single texts, and
  existing settings work as before.
- `client_search.labels.contacting` translates the status shown while the
  Ollama query embedder is contacted.

### Changed

- **Sites with `lang: da` switch from English to Danish**, including the
  `Artikel` and `Side` result types. Check any CSS, script or test that relies
  on the English texts.
- Texts missing from a Danish `labels` set are now Danish instead of English.
- An English page on a Danish site shows English texts; it used the site's
  Danish `labels` before.
- Dates in related articles follow `<html lang>` instead of the visitor's
  browser language.
- New runtime dependency: `jekyll-i18n-flow`.

### Fixed

- `<html lang="da-DK">` finds the texts for `da`.

## 0.7.0 — 2026-12-24

### Added

- `client_search.labels` translates every text the gem shows visitors: the
  search form, the dropdown, status messages, "Read more", result counts and
  the related-articles section. Give one set for the site or one per language;
  the page's `lang` picks the set. Texts you leave out stay English.

## 0.6.0 — 2026-12-22

### Added

- Each search result shows its type (`Article`, `Page`, or the collection or
  `search_type` name) on the search page and in the dropdown. `type_labels`
  renames the labels or turns them off.
- Front matter switches: `search: false` / `search: true`, `search_type` and
  `search_related: false`.
- `client_search.related.collections` limits related articles to the listed
  sources (collection labels, `pages` for pages). Other documents stay
  searchable but are neither compared nor embedded for related articles, so a
  large collection such as a photo gallery no longer makes related analysis
  grow with it.

## 0.5.3 — 2026-12-21

### Changed

- Related articles are much faster: each embedding vector is validated and its
  norm computed once instead of once per pair, and each pair is scored once
  (`SimilarityMatrix`). Results are identical. On 225 documents: 38 s → 6 s.
- The related-articles result is stored in Jekyll's disk cache
  (`.jekyll-cache`) under a SHA-256 of the documents, the related settings and
  the analyzer code, so a build where none of them changed skips the
  comparison.

## 0.5.2 — 2026-12-03

### Changed

- `{% search_form %}` and `{% search_dropdown %}` now emit `<script defer>`
  tags — runtime scripts no longer block HTML parsing. Deferred scripts
  execute in document order after parsing, keeping the engine → runtime
  config → shared → tag → adapter chain intact and guaranteeing the DOM is
  ready when adapters self-invoke. `{% related_articles %}` scripts stay
  synchronous so the documented inline `ClientSearchRelated.run({...})`
  customization pattern keeps working.
- npm dev-deps: `markdownlint-cli2` 0.24.0 → 0.24.2, `eslint` ~10.14.0 →
  ~10.15.0.
- `jsdom` test-environment bump ^30.1.3 → ^31.0.1 — v31 breaking areas
  (napi-rs canvas backend, CSS engine rewrite, blocking-script parse
  pauses, `load` now window-only, `document.open` listener clearing) are
  unused by the suite; all 156 tests pass.
- Dev-tooling bumps: `ollama-ruby` 1.26.0 → 1.27.2, `rubocop` 1.92.2 →
  1.92.3 (plus transitive: `infobar` 0.17.0, `complex_config` 0.28.0,
  `excon` 1.12.0, `kramdown` 2.6.1, `parser` 3.3.14.0, `prism` 2.1.0).
- Development Ruby pin bumped to 3.4.13 (CVE-2026-132825); `ruby/setup-ruby` bumped to v1.343.0.
- npm override: `cross-spawn` ^7.1.0 — fixes GHSA-ghv9-86vm-4v8m
  (critical, Windows command injection), a transitive eslint dep pinned to
  ^7.0.6.

## 0.5.1 — 2026-11-10

### Changed

- Gemspec `description` now renders as RDoc on rubygems.org — the heredoc
  opens with an `==`-level heading at column 0 so the gem page shows
  headings and bullet lists instead of one plain paragraph.

## 0.5.0 — 2026-11-08

### Added

- `rake docs:demo` — captures the checked-in illustrative overview as
  animated AVIF + WebP + static PNG (headless Chrome + ffmpeg + img2webp;
  build-host tools), embedded in README via `<picture>`. Examples are
  schematic, not generated from a live Jekyll build.

- Dev-tooling bumps: `markdownlint-cli2` 0.24.0, `eslint` ~10.14.0,
  `globals` 17.14.0, `rubocop` 1.92.2, `ollama-ruby` 1.26.0,
  `excon` 1.11.0, `sass-embedded` 1.108.1, `addressable` 2.9.2,
  `csv` 3.3.7, `io-console` 0.9.5, `parser` 3.3.13.0,
  `irb` 1.19.0, `tins` 1.62.0; `BUNDLED WITH` 4.0.9 → 4.0.24.

### Changed

- The live dropdown now follows the ARIA combobox/listbox pattern:
  focused input with `aria-activedescendant`, uniquely identified plain
  text options, and no nested links inside listbox options.
- CI Node.js matrix is now `24` / `26` — matching the `engines:
  >=24` floor. Node 22 dropped (maintenance-only).
- CI action pins bumped: `ruby/setup-ruby` v1.338.0,
  `sonarqube-scan-action` v8.4.1, `semgrep` image 1.183.0.
- `spec/search_index_page_spec.rb` expanded — now covers the default
  root-level output path (`search-index.json`), an empty document
  list, and field/order preservation.
- `test/meta.test.js` cross-engine check split into one named `test()`
  per exact-match query — a single failure no longer hides the
  remaining queries.

### Fixed

- Benchmark scripts access environment via `ENV.fetch("KEY", default)`
  instead of `ENV["KEY"] || default` (SonarQube: environment variable
  access without a default value).
- SonarQube coverage denominator no longer counts `benchmarks/**` —
  the ~850 lines of manual benchmark tooling are not instrumented by
  SimpleCov, which diluted the reported project coverage to ~50%.

### Security

- `overrides` pins `re2js` 2.8.8 — markdownlint 0.42.0 (via
  markdownlint-cli2 0.24.0) pins the vulnerable 2.8.6 (ReDoS in
  lookbehind matching, GHSA-gg6h-894w-4m9c).
- `nokogiri` 1.19.7 (dev-only, via `ollama-ruby`) — fixes
  GHSA-3w22-6jfg-527w (use-after-free), GHSA-4p39-36wj-23h4
  (mutation XSS), GHSA-v995-44v6-5fqm (JRuby SSRF).

## 0.4.0 — 2026-10-24

- Dev-tooling bump: `jsdom` 30.1.3 (patch).

### Added

- `benchmarks/embedding_model_benchmark.rb`,
  `benchmarks/related_model_benchmark.rb`, and
  `benchmarks/related_quality_judge.rb` — measure Ollama embedding
  latency per model on a real site, compare `related` output across
  models, and score judged relevance with a blind LLM judge
  (10 local embedding models benchmarked on a 152-document site).
- `embeddinggemma-2` document/query prefixes (same prompt format as
  `embeddinggemma`), `voyage-4-nano` prefixes (open-weight Voyage
  model via community GGUF), and `qwen3-embedding` prefixes (official
  instruct-format query prefix; empty document prefix).
- README model-selection guidance: measured per-document latency table,
  LLM-judged quality ratings, quality-per-cost value index, amortized
  yearly cost, `qwen3-embedding` build-time-only notes, and the
  `localhost` → `127.0.0.1` loopback gotcha.
- Split index/related embedding models: `semantic.index_model` selects
  the Ollama model whose vectors go into `search-index.json` (must match
  the browser query embedder); `related.index_model` selects the model
  used for related-article analysis. Both default to `embedding.model`;
  equal models share one embedding pass, divergent models embed each
  document twice into separate cached vector fields.
  `semantic.document_prefix` / `semantic.query_prefix` override the
  index model's prefixes. Related-model vectors are cached separately
  in `.jekyll-client-search-related-cache.json` and never written to
  the index.
- `embeddinggemma-2` (`:270m`, `:570m`, untagged) maps to
  `onnx-community/embeddinggemma-2-ONNX` for the transformers.js query
  embedder. `test/onnx-parity.test.js` is an opt-in check
  (`ONNX_PARITY=1`, requires `@huggingface/transformers` and a running
  Ollama) that compares ONNX and Ollama vectors and rankings;
  `embeddinggemma:300m` remains the verified mapping.

### Changed

- Default `embedding.model` is now `embeddinggemma-2:570m` (was
  `embeddinggemma:300m`) — the judged-quality leader among license-free
  local models (111 vs 96) at ~2.5× the per-document latency; its text
  vectors are byte-identical to `embeddinggemma-2:270m`. The
  transformers.js query embedder maps it to
  `onnx-community/embeddinggemma-2-ONNX`; sites that prefer the verified
  browser mapping can set `semantic.index_model: embeddinggemma:300m`
  while related analysis stays on the default model.
- CI: Semgrep moved from an inline `pip3 install semgrep==1.176.0` pin to hashed `.github/requirements-ci.txt` (compiled from `requirements-ci.in`, Python 3.12), installed with `--require-hashes`. Bumped Semgrep to 1.180.0; the version is now Dependabot-visible via a new `pip` ecosystem entry for `/.github`.

### Fixed

- A `localhost` `embedding.base_url` (the default) is resolved once to
  the loopback literal that accepts a TCP connection — `127.0.0.1` or
  `[::1]` — because `ollama-ruby`/Excon does not fall back across
  address families and Ollama commonly listens on IPv4 loopback only.
  Embedding calls that died with `Excon::Error::Socket "Broken pipe"`
  when `localhost` resolved to `::1` first now connect on both
  IPv4-only and IPv6-only servers.

## 0.3.5 — 2026-10-06

### Fixed

- `LICENSE` now contains the verbatim AGPL-3.0 text (was a 22-line
  stub that license scanners could not detect); README keeps the
  copyright attribution.

### Added

- Codecov coverage reporting: CI uploads Cobertura XML (via `simplecov-cobertura`) from the Ruby 3.4 / Node 24 matrix job, with `codecov.yml` status checks (85% project/patch targets) and a README badge
- `rake version:check_consistency` — two-axis drift check: doc floor
  literals (`Ruby >= X.Y`, `TargetRubyVersion`) against the gemspec,
  full `X.Y.Z` pins against `.ruby-version`. `rake version:pre_release`
  runs it with `check_changelog`.

### Changed

- `release.yml` no longer hardcodes the Ruby pin — `setup-ruby` reads
  `.ruby-version` (single source for dev/release; the 3.2 floor stays a
  deliberate gemspec literal proven by the CI matrix).
- `rbenv` instructions in README/README.developer.md now derive from
  `.ruby-version` instead of restating the pin.
- Git hooks moved to tracked `bin/hooks/` enabled via `core.hooksPath`
  — `bin/install-hooks.sh` no longer generates copies into `.git/hooks`.
- `spec/spec_helper.rb` autoloads `spec/support/**/*.rb`.
- Removed stale literal counts from docs (test examples, Semgrep rule
  counts) — numbers that change on their own aren't restated.

### Security

- Dev-tooling audit gate: `scripts/npm-audit.mjs` + `.audit-allow.json`
  replace the bare `npm audit` CI step — patchable transitive deps are
  forced to fixed versions via `overrides` (smol-toml, katex), and only
  explicitly allowlisted unpatched advisories are tolerated (braces,
  dev-only, no patched release).

## 0.3.4 — 2026-09-11

### Added

- SonarQube Cloud badge in README.md (project key: `gundestrup_jekyll-client-search`)

### Fixed

- Verify `event.origin` in transformers-worker.js `message` listener to prevent cross-origin message injection (SonarQube: `javascript:S2819`, CRITICAL)
- Add `--ignore-scripts` to `npm ci` in CI to prevent lifecycle script execution during dependency installation (SonarQube: `githubactions:S6505`)
- Pin Semgrep to `1.176.0` with `--only-binary :all:` in CI to prevent setup script execution and lock resolved versions (SonarQube: `githubactions:S8541`, `githubactions:S8544`)
- Wrap `normalize` and `resultElement` callbacks in anonymous functions in `.map()` calls to avoid passing unexpected iterator arguments (SonarQube: `javascript:S7727`)
- Wrap `search` callback in anonymous function in `.forEach()` call in benchmark (SonarQube: `javascript:S7727`)
- Replace `parseInt` with `Number.parseInt` in dropdown and related runtimes (SonarQube: `javascript:S7773`)

## 0.3.3 — 2026-09-11

### Refactored

- Extract duplicated `normalize` function from `client-search-base.js` and `client-search-dropdown.js` into new shared module `assets/client-search-shared.js` (exposes `window.ClientSearchShared.normalize` and `window.ClientSearchShared.coreFields`) — eliminates CodeFactor duplicate-code finding and ensures consistent normalization across both runtimes

## 0.3.2 — 2026-09-10

### Added

- Semgrep security scan in CI (`semgrep ci` job in `.github/workflows/ci.yml`) — runs on every push and pull request using the `SEMGREP_APP_TOKEN` secret and the Semgrep Pro engine with the organization's full policy (2,900+ rules)
- `.semgrep.yml` with custom Ruby ReDoS detection rules and usage documentation
- Semgrep step in pre-commit hook (`bin/install-hooks.sh`)
- Dependabot configuration for GitHub Actions (`.github/dependabot.yml`) — weekly SHA-pinned action updates
- CodeFactor and Semgrep badges in README.md
- Documentation of CodeQL, Semgrep, CodeFactor, and Dependabot in README.md, README.developer.md, and AGENTS.md
- Semgrep usage guide in README.developer.md (local commands, nosemgrep annotations, SHA pinning)

### Fixed

- Pin all GitHub Actions to full 40-character commit SHAs with version comments to prevent supply-chain attacks via mutable tag repointing (Semgrep: `github-actions-mutable-action-tag`)
- Replace `Object.assign({}, entry, ...)` in benchmark with explicit field construction to avoid mass-assignment taint (Semgrep: `insecure-object-assign`)
- Replace manual arXiv query string with `URI.encode_www_form` for correct URL encoding (Semgrep: `avoid-tainted-http-request`)

### Changed

- Add `nosemgrep` annotations with justifications for false positives (static ERB template, array-form `Open3.capture2`, fixed-host arXiv request) and acceptable risks (local loopback Ollama HTTP in tests and benchmarks)

## 0.3.1 — 2026-09-09

### Fixed

- Fix CodeQL `rb/bad-tag-filter` (high) in `DocumentBuilder#clean` — closing tag regex `</script\s*>` only matched whitespace before `>`, missing browser-accepted tags like `</script\t\n bar>`; changed to `</script[^>]*>` and `</style[^>]*>` to match any non-`>` content
- Fix CodeQL `rb/polynomial-redos` (high) in `RelatedTag` — `\s*` patterns between optional groups in SYNTAX regex caused O(n²) backtracking on input with many spaces; replaced single regex with token-split parser that validates each token individually

### Changed

- Update `simplecov` 1.1.1 → 1.2.0
- Update `google-protobuf` 4.36.0 → 4.36.1 (transitive)
- Update `sass-embedded` 1.103.1 → 1.104.0 (transitive)
- Update `eslint` 10.9.1 → 10.10.0 (dev)
- Update `globals` 17.11.0 → 17.12.0 (dev)

## 0.3.0 — 2026-09-02

### Added

- `{% search_dropdown %}` Liquid tag — compact live-search dropdown for navbars and headers with keyboard navigation (Arrow/Enter/Escape), lazy index loading, icon support, and framework-agnostic semantic HTML (no Bulma/Bootstrap/Tailwind classes)
- `DropdownConfiguration` class with `enabled`, `max_items`, `min_chars`, `debounce_ms`, `redirect_url` options
- `assets/client-search-dropdown.js` runtime (434 lines) — two-stage search (AND first, fuzzy OR fallback), shared index cache with the base runtime, multi-instance support via `[data-client-search-dropdown]` attributes, icon rendering from `icon_field`
- `max:N` parameter on `{% related_articles %}` tag (e.g. `{% related_articles max:3 %}`, `{% related_articles sort:date max:10 %}`)
- `max_items` config option for `related` section (default: 5)
- Dropdown config included in generated `search-runtime-config.js`
- `dropdown_enabled?` accessor and dropdown asset in `runtime_assets`
- HTML-escaping (via `CGI.escapeHTML`) for `engine_url`, `engine_sri`, and `engine_crossorigin` attributes in `SearchTag` script output
- Defensive guard with `simplecov:disable` annotation for unreachable `embedder_asset` nil branch in `SearchTag`
- Ollama embedding adapter tests for empty/invalid responses and standard error handling
- Related analyzer tests for semantic-only similarity matching
- System test assertions for embeddings/retrieval content matching and non-ASCII query robustness

### Changed

- `related.max_items` default changed from `nil` (unlimited) to `5`
- `Configuration#initialize` refactored — extracted `normalize_configured` helper for cleaner config validation
- Runtime config page now merges `dropdown` config alongside `liveSearch`
- `SearchTag` and `RelatedTag` now return empty string when `site` is nil or `client_search` is `false` (previously crashed on nil site)
- Meta test (`test/meta.test.js`) converted from `forEach` to `for` loops to properly `await` settle in cross-engine comparison
- System tests strengthened with content assertions and non-ASCII robustness checks
- AGENTS.md restructured — split developer info to README.developer.md, added dropdown architecture entries
- README.developer.md expanded with coverage documentation, spec file table, and SimpleCov branch coverage notes
- README.md updated with dropdown section, related `max:N` docs, and CSS styling examples for dropdown

### Fixed

- `SearchTag#render` no longer raises on nil site (now returns empty string)
- `RelatedTag#render` no longer raises on nil site or `client_search: false` config
- Meta test race condition — `forEach` callback couldn't `await settle()`, causing flaky cross-engine comparisons; fixed by switching to `for` loops

## 0.2.0 — 2026-08-27

### Added

- Generic `passthrough_fields` config option: external plugins declare which document `data` fields to forward into the search index (e.g. `file_type`, `icon_url`, `icon_set` from jekyll-documents)
- Field renaming in `passthrough_fields`: entries can be strings (same name) or hashes (`{source => target}`) for integration with other search conventions
- `icon_field` config option (default: `"icon_url"`): tells the browser runtime which field to render as an `<img>` icon before the result title; set to `null` to disable
- Search index now includes `source` (collection label: `posts`, `pages`, etc.) — always present, set by the generator
- Result `<article>` elements carry `data-source`, `data-categories`, `data-tags`, plus `data-*` for all passthrough fields (snake_case → data-kebab-case) for CSS-based result customization

### Fixed

- Allow whitespace in script/style end tags in `DocumentBuilder#clean` (`</script\s*>` instead of `</script>`) — CodeQL: bad HTML filtering regexp
- Fix polynomial ReDoS in `SearchTag` and `RelatedTag` syntax regexes — strip markup before matching, remove leading/trailing `\s*` patterns that caused O(n²) backtracking (CodeQL: polynomial regex on uncontrolled data)

### Changed

- Simplified release workflow to tag-push trigger (`push: tags: v*`) — no manual `gh release create` needed
- Switched to RubyGems trusted publishing (`rubygems/release-gem@v1` with OIDC)
- Centralized version in `version.rb` as single source of truth — removed `version` field from `package.json`
- Added `rake version:bump` and `rake version:check_changelog` tasks
- Added CHANGELOG gate to release workflow (fails if entry missing for the version)
- Added `npm audit` and `npm outdated` (non-blocking) to CI
- Replaced pre-commit hook with rubocop-only (fast); added pre-push hook (rubocop + rspec)
- Dropped reek from quality stack (KISS — marginal value on a small gem)
- Aligned AGENTS.md to the open convention; added CLAUDE.md and .windsurfrules pointer files

## 0.1.0 — 2026-08-25

- Add a pluggable search engine architecture with a base runtime and adapters.
- Support `minisearch`, `elasticlunr`, and `semantic` engines via `engine` config.
- Split the browser runtime into `client-search-base.js` (engine-agnostic shell
  that owns the two-stage search strategy) and per-engine adapters under
  `assets/adapters/` that act as pure translators.
- Add ElasticLunr adapter that translates the uniform query model into
  ElasticLunr's native API.
- Add semantic adapter that ranks documents by cosine similarity against
  pre-computed embeddings, supports async/typed-array query vectors, caches
  query embeddings, and ignores stale asynchronous results.
- Add packaged query embedders for semantic search: transformers.js running
  entirely in the browser (default) and an Ollama-compatible remote HTTP API.
  Generate browser embedder configuration from `_config.yml`, support fully
  self-hosted library/model/WASM assets, and apply model-specific asymmetric
  document/query prefixes for EmbeddingGemma and Nomic.
- Pin transformers.js, run browser model inference in a Web Worker, add
  loading progress, retry/timeout controls, query truncation, strict finite
  vector/dimension validation, and main-thread fallback.
- Add optional engine-aware live search with configurable minimum length,
  lexical/semantic debounce, URL synchronization, stale-result protection,
  and cancellation of obsolete remote API requests.
- Add optional build-time related-article analysis combining shared tags,
  exact/parent categories, and vector similarity above a configurable cutoff.
  Write relations to a separate JSON artifact and provide a lightweight
  browser renderer with relevance/newest sorting; search results can also be
  sorted by relevance or publication date, and lexical indexes can omit
  temporary analysis embeddings.
- Add `{% related_articles %}` Liquid tag for one-line adoption in any post
  layout. Supports `sort:date` and `no_scripts` parameters; renders nothing
  when related is disabled.
- Add `{% search_form %}` Liquid tag for config-driven search form + scripts.
  Outputs the form HTML, status/results containers, and all runtime scripts
  (engine library, runtime config, embedder config, query embedder, base
  runtime, adapter) in the correct order based on `_config.yml`. Supports
  `scripts_only` and `no_scripts` modes. Changing engines requires zero
  template changes.
- Enable live search by default for lexical engines (MiniSearch, ElasticLunr)
  and disable by default for semantic (to avoid embedding every keystroke).
  Form submission always remains available. Set `live_search.enabled: false`
  to restore submit-only behavior.
- Add `engine_url`, `engine_sri`, and `engine_crossorigin` config options
  with per-engine CDN defaults (MiniSearch 7.2.0, ElasticLunr 0.9.5).
  Override to self-host or pin a version; set `engine_sri` for Subresource
  Integrity.
- Add rake tasks `jekyll_client_search:reference_files` (list, diff, and
  status of reference files) and `jekyll_client_search:install` (copy
  reference layouts/includes into the consuming site, with overwrite
  protection for modified copies).
- Ship reference `_includes/related-articles.html` and
  `_layouts/post-with-related.html` for copy-paste adoption.
- Extend `client-search-related.js` with `renderItem` callback for custom
  list item rendering, `filter` callback for narrowing visible relations,
  richer default rendering (date, shared tags, shared categories, excerpt),
  and `data-related-sort` attribute support for the Liquid tag.
- Add fixture site demo page (`spec/fixtures/site/related-test.html`) and
  post layout (`spec/fixtures/site/_layouts/post.html`) exercising all
  related-articles adoption paths. Add system tests verifying relations file
  structure, runtime asset copying, Liquid tag rendering, demo page content,
  self-exclusion, and score sorting.
- Add embedding generation at build time via a local Ollama server using
  the `ollama-ruby` gem (optional dependency, lazy-loaded).
- Add incremental indexing via an atomically written content-hash cache
  (`.jekyll-client-search-cache.json`) — unchanged documents reuse cached
  embeddings only when the provider, model, endpoint, and schema match.
- Add configurable Ollama connection/read timeouts and fail semantic builds by
  default when an embedding cannot be generated.
- Report browser query-embedding failures as unavailable instead of presenting
  them as valid zero-result searches.
- Load only `cgi/escape` for Ruby 3.5 compatibility.
- Add uniform JS test suite parameterized over all adapters — the same
  assertions run against each engine.
- Add Ruby system tests that build an 80-post fixture of 40 Wikipedia articles
  and 40 unique arXiv papers per engine, plus JS system tests for baseline
  results (AND, OR fallback, cross-domain) in jsdom.
- Add Ollama integration tests that generate real embeddings via a local
  Ollama server with `embeddinggemma:300m` and verify cache reuse.
- Add RuboCop, ESLint, SimpleCov thresholds, and Ruby/JavaScript dependency
  audits to CI.
- Add reproducible performance history for cold, warm, incremental, index-size,
  query-embedding, and engine-core search latency measurements.
- Correct fixture documentation and make the Wikipedia/arXiv regeneration
  scripts remove dated outputs correctly; arXiv regeneration now deduplicates
  paper IDs across category queries and records the actual per-paper license.
- Add `wikipedia_oldid` and permanent revision links to all Wikipedia fixture
  posts so the exact downloaded version can be referenced as articles change.
- Remove arXiv fixture posts from the repository due to mixed/restrictive
  licenses (some papers use CC BY-NC, CC BY-NC-ND, or arXiv non-exclusive
  licenses that do not clearly permit redistribution). Developers run
  `download_arxiv.rb` locally to fetch them. The committed baseline JSON
  and semantic embeddings remain as stable test artifacts. See
  README.developer.md and NOTICE for details.
- Add README.developer.md with fixture setup and LLM/vector testing
  instructions, and a NOTICE file with source attribution.
- Make JS system, gold, comparison, and meta tests consume required committed
  baseline fixtures directly, eliminating order-dependent test setup and skips.
- Preserve `#` as the safe link fallback for incomplete index records.
- Document `jekyll-pagefind` as a recommended alternative for users who
  want Pagefind's HTML-crawling indexing approach.
- Add a safe Jekyll generator for MiniSearch JSON indexes.
- Support posts and configurable custom collections.
- Optionally include titled Jekyll pages.
- Include searchable title, excerpt, content, categories, and tags fields.
- Copy the browser runtime asset into the consuming site's assets directory.
- Add RSpec coverage for configuration and document normalization.
- Add Gundestrup.dk as the local integration test platform.
- Validate configuration and reject unsafe output paths.
- Deduplicate indexed documents and normalize searchable metadata.
- Harden browser result rendering with DOM APIs and same-origin URLs.
- Add runtime asset, generated page, page indexing, disabled mode, and edge-case tests.
- Add browser runtime behavior and URL-safety tests with Node.js and jsdom.
- Standardize development on Ruby 3.4.10 and test supported Ruby 3.2, 3.3,
  and 3.4 versions in CI with Bundler 4.0.9.
- License the gem under AGPL-3.0-or-later.
- Rename gem from `jekyll-elasticlunr-search` to `jekyll-client-search`.
- Replace Elasticlunr.js browser runtime with MiniSearch 7.2.0.
- Implement two-stage search: exact AND with prefix, then fuzzy OR fallback.
- Change configuration key from `elasticlunr_search` to `client_search`.
