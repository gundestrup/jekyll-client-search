# frozen_string_literal: true

require "cgi/escape"
require "jekyll-i18n-flow"

module Jekyll
  module ClientSearch
    # The gem's own visitor-facing texts. They come from `locales/`, and a site
    # overrides them with +client_search.labels+: one set for the whole site,
    # or one set per language.
    class Labels
      Language = Jekyll::I18nFlow::Language
      CATALOG = Jekyll::I18nFlow::Catalog.new(File.expand_path("../../../locales", __dir__))
      ENGLISH = CATALOG.locale(Language::DEFAULT)

      # Shown by the browser scripts, which hold a copy of the English texts.
      RUNTIME_KEYS = %w[
        read_more result results no_results prompt min_chars waiting searching loading unavailable
        contacting loading_model embedding_query
      ].freeze

      # Result types with a text here; renamed with +type_labels+, not +labels+.
      TYPES = %w[article page].freeze

      KEYS = (ENGLISH.keys - TYPES.map { |type| "type_#{type}" }).freeze

      def initialize(configured, site_lang)
        @configured = configured.nil? ? {} : configured
        validate!
        @texts = CATALOG.with_overrides(@configured, source: "client_search.labels")
        @languages = @texts.languages | configured_languages
        @site_lang = supported(site_lang) || Language::DEFAULT
      end

      # HTML-escaped text for a Liquid tag on a page in +lang+.
      def html(key, lang = nil)
        CGI.escapeHTML(@texts.text(key, supported(lang) || @site_lang))
      end

      # HTML-escaped text for the page being rendered.
      def for_page(context)
        ->(key) { html(key, context["page.lang"]) }
      end

      # Names of the built-in result types in the site's language.
      def types
        TYPES.to_h { |type| [type, @texts.text("type_#{type}", @site_lang)] }
      end

      # Sets for the browser, keyed by language, with the texts that differ
      # from English. "" is the site default. Empty when all of it is English.
      # @param page_langs [Array] every `lang` used by a page or document
      def runtime(page_langs = [])
        used = page_langs.uniq.filter_map { |lang| supported(lang) }
        languages = ([Language::DEFAULT] | configured_languages | used) - [@site_lang]
        sets = languages.to_h { |lang| [lang, runtime_set(lang)] }
        sets[""] = runtime_set(@site_lang)
        sets.values.all?(&:empty?) ? {} : sets
      end

      private

      # The normalized language when it, or its parent, has texts.
      def supported(lang)
        candidates = Language.candidates(lang)
        candidates.first if candidates.intersect?(@languages)
      end

      def configured_languages
        per_language? ? @configured.keys.filter_map { |lang| Language.normalize(lang.to_s) } : []
      end

      def runtime_set(lang)
        @texts.table(lang).slice(*RUNTIME_KEYS).reject { |key, text| ENGLISH[key] == text }
      end

      def per_language?
        @configured.any? && @configured.values.all?(Hash)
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
