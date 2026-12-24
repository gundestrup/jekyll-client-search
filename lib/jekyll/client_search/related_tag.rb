# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Liquid tag that renders the related-articles container, sort control,
    # and runtime scripts in one line. Drop into any post layout:
    #
    #   {% related_articles %}
    #   {% related_articles sort:date %}
    #   {% related_articles max:3 %}
    #   {% related_articles sort:date max:3 %}
    #   {% related_articles no_scripts %}
    #
    # When +related.enabled+ is false the tag renders nothing, so it is safe
    # to leave in a layout even when the feature is off.
    class RelatedTag < Liquid::Tag
      TOKEN_SYNTAX = /\A(sort:\w+|max:\d+|no_scripts)\z/

      def initialize(tag_name, markup, tokens)
        super
        # No validation here: `{% comment %}` still parses nested tags, so
        # `initialize` runs on commented-out tags. Validate in `render` —
        # a bad tag inside a comment must not break the build.
        @markup = markup.to_s.strip
      end

      def render(context)
        parse_tokens(@markup)
        site = context.registers[:site]
        return "" if site.nil?

        config = site.config.fetch("client_search", {})
        return "" if config == false
        return "" unless related_enabled?(config)

        asset_prefix = asset_prefix(site)
        sort_attr = @sort ? " data-related-sort=\"#{@sort}\"" : ""
        max_attr = resolve_max_attr(config)
        scripts = build_scripts(asset_prefix)
        build_html(sort_attr, max_attr, scripts, page_texts(config, context))
      end

      private

      def page_texts(config, context)
        Labels.new(config["labels"], context.registers[:site].config["lang"]).for_page(context)
      end

      def parse_tokens(markup)
        return if @parsed

        @parsed = true
        @sort = nil
        @max_items = nil
        @include_scripts = true
        return if markup.empty?

        markup.split(/\s+/).each { |token| apply_token(token) }
      end

      def apply_token(token)
        raise Liquid::SyntaxError, syntax_error_msg unless token.match(TOKEN_SYNTAX)

        case token
        when /\Asort:(\w+)\z/ then @sort = Regexp.last_match(1)
        when /\Amax:(\d+)\z/
          @max_items = Regexp.last_match(1).to_i
          raise Liquid::SyntaxError, "related_articles: max must be greater than zero" if @max_items < 1
        when "no_scripts" then @include_scripts = false
        end
      end

      def syntax_error_msg
        "related_articles: invalid syntax. Use {% related_articles %}, " \
          "{% related_articles sort:date %}, {% related_articles max:3 %}, " \
          "or {% related_articles no_scripts %}"
      end

      def related_enabled?(config)
        related = config.fetch("related", {})
        related["enabled"] == true
      end

      def asset_prefix(site)
        baseurl = site.config["baseurl"].to_s.gsub(%r{\A/+|/+$}, "")
        baseurl.empty? ? "" : "/#{baseurl}"
      end

      # Unlike ScriptTags consumers, these stay synchronous on purpose: the
      # documented customization pattern is an inline
      # `ClientSearchRelated.run({...})` call right after the script tags,
      # which would run before a deferred client-search-related.js.
      def build_scripts(prefix)
        return "" unless @include_scripts

        "\n<script src=\"#{prefix}/assets/search-runtime-config.js\"></script>\n" \
          "<script src=\"#{prefix}/assets/client-search-related.js\"></script>"
      end

      def resolve_max_attr(config)
        related = config.fetch("related", {})
        max = if @max_items
                @max_items
              elsif related.key?("max_items")
                related["max_items"]
              else
                5
              end
        max.nil? ? "" : " data-related-max=\"#{max}\""
      end

      def build_html(sort_attr, max_attr, scripts, text)
        <<~HTML
          <section class="related-articles-section">
            <label for="related-sort">#{text.call('related_sort')}</label>
            <select id="related-sort">
              <option value="relevance">#{text.call('related_relevance')}</option>
              <option value="date">#{text.call('related_newest')}</option>
            </select>
            <div id="related-articles" data-related-heading="#{text.call('related')}"#{sort_attr}#{max_attr}></div>
          </section>#{scripts}
        HTML
      end
    end
  end
end

Liquid::Template.register_tag("related_articles", Jekyll::ClientSearch::RelatedTag)
