# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Liquid tag that renders the search form, status/results containers,
    # and all runtime scripts in one line — config-driven so changing engines
    # in _config.yml requires zero template changes.
    #
    #   {% search_form %}
    #   {% search_form scripts_only %}  — just scripts (custom form HTML)
    #   {% search_form no_scripts %}    — just form HTML (user loads scripts)
    #
    # When client_search is disabled the tag renders nothing.
    class SearchTag < Liquid::Tag
      include ScriptTags

      SYNTAX = /\A(scripts_only|no_scripts)?\z/

      def initialize(tag_name, markup, tokens)
        super
        # No validation here: `{% comment %}` still parses nested tags, so
        # `initialize` runs on commented-out tags. Validate in `render` —
        # a bad tag inside a comment must not break the build.
        @markup = markup.to_s.strip
      end

      def render(context)
        validate_markup!
        site = context.registers[:site]
        return "" if site.nil?

        config_hash = site.config.fetch("client_search", {})
        return "" if config_hash == false
        return "" unless config_hash["enabled"] != false

        configuration = Configuration.new(site)
        baseurl = site.config["baseurl"].to_s.gsub(%r{\A/+|/+$}, "")
        prefix = baseurl.empty? ? "" : "/#{baseurl}"

        form_html = build_form(configuration, context)
        return form_html if @mode == "no_scripts"

        scripts = build_scripts(configuration, prefix)
        return scripts if @mode == "scripts_only"

        "#{form_html}\n#{scripts}"
      end

      private

      def validate_markup!
        return if @mode

        unless (match = @markup.match(SYNTAX))
          raise Liquid::SyntaxError,
                "search_form: invalid syntax. Use {% search_form %}, " \
                "{% search_form scripts_only %}, or {% search_form no_scripts %}"
        end

        @mode = match[1] || "full"
      end

      def build_form(configuration, context)
        search = configuration.labels.for_page(context).call("search")
        <<~HTML
          <form id="search-form" role="search">
            <label class="is-sr-only" for="search-query">#{search}</label>
            <input id="search-query" type="search" name="q" placeholder="#{search}">
            <button type="submit">#{search}</button>
          </form>
          <div id="search-status" aria-live="polite"></div>
          <div id="search-results"></div>
        HTML
      end

      def build_scripts(configuration, prefix)
        script_tags(configuration, prefix, "client-search-base.js",
                    extra: embedder_scripts(configuration, prefix))
      end

      def embedder_scripts(configuration, prefix)
        return [] unless semantic_with_embedder?(configuration)

        scripts = ["<script src=\"#{prefix}/assets/search-embedder-config.js\" defer></script>"]
        embedder_asset = configuration.query_embedder_asset
        # simplecov:disable branch
        # Defensive guard: semantic_with_embedder? already excludes the "none"
        # type, and both "transformers" and "ollama_api" always return an asset.
        # This branch is unreachable with current embedder types but protects
        # against future types that may have no script asset.
        scripts << "<script src=\"#{prefix}/#{embedder_asset}\" defer></script>" if embedder_asset
        # simplecov:enable branch
        scripts
      end

      def semantic_with_embedder?(configuration)
        configuration.engine == "semantic" &&
          configuration.embedding_enabled? &&
          configuration.query_embedder_type != "none"
      end
    end
  end
end

Liquid::Template.register_tag("search_form", Jekyll::ClientSearch::SearchTag)
