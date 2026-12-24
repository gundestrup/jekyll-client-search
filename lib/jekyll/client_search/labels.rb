# frozen_string_literal: true

require "cgi/escape"

module Jekyll
  module ClientSearch
    # The gem's own visitor-facing texts, overridden by +client_search.labels+:
    # one set for the whole site, or one set per language. Missing texts stay
    # English.
    class Labels
      # Rendered by the Liquid tags.
      TAG_DEFAULTS = {
        "search" => "Search",
        "placeholder" => "Search…",
        "suggestions" => "Search suggestions",
        "related" => "Related articles",
        "related_sort" => "Sort related articles",
        "related_relevance" => "Most related",
        "related_newest" => "Newest"
      }.freeze

      # Rendered in the browser; the English texts live in client-search-shared.js.
      RUNTIME_KEYS = %w[
        read_more result results no_results prompt min_chars waiting searching loading unavailable
        loading_model embedding_query
      ].freeze

      KEYS = (TAG_DEFAULTS.keys + RUNTIME_KEYS).freeze

      def initialize(configured, site_lang)
        @configured = configured.nil? ? {} : configured
        @site_lang = site_lang.to_s
        validate!
      end

      # HTML-escaped text for a Liquid tag on a page in +lang+.
      def html(key, lang = nil)
        CGI.escapeHTML(texts_for(lang).fetch(key) { TAG_DEFAULTS.fetch(key) })
      end

      # HTML-escaped text for the page being rendered.
      def for_page(context)
        ->(key) { html(key, context["page.lang"]) }
      end

      # Sets for the browser, keyed by language. "" is the site default.
      def runtime
        sets = per_language? ? @configured.transform_keys(&:to_s) : {}
        sets = sets.merge("" => texts_for(nil))
        sets.transform_values { |set| set.transform_keys(&:to_s).slice(*RUNTIME_KEYS) }
            .reject { |_lang, set| set.empty? }
      end

      private

      def per_language?
        @configured.any? && @configured.values.all?(Hash)
      end

      def texts_for(lang)
        return @configured.transform_keys(&:to_s) unless per_language?

        sets = @configured.transform_keys(&:to_s)
        (sets[lang.to_s] || sets[@site_lang] || {}).transform_keys(&:to_s)
      end

      def validate!
        fail_with("must be a mapping") unless @configured.is_a?(Hash)

        (per_language? ? @configured.values : [@configured]).each { |set| validate_set!(set) }
      end

      def validate_set!(set)
        unknown = set.keys.map(&:to_s) - KEYS
        fail_with("has unknown keys: #{unknown.join(', ')}") if unknown.any?
        return if set.values.all?(String)

        fail_with("must contain only texts")
      end

      def fail_with(problem)
        raise Jekyll::Errors::FatalException, "client_search labels #{problem}"
      end
    end
  end
end
