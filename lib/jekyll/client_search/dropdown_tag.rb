# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Liquid tag that renders a compact live-search dropdown suitable for
    # navbars and headers. Framework-agnostic — emits semantic HTML with
    # data attributes, no CSS classes from any framework.
    #
    #   {% search_dropdown %}
    #   {% search_dropdown max:10 %}
    #   {% search_dropdown scripts_only %}
    #   {% search_dropdown no_scripts %}
    #
    # When client_search is disabled the tag renders nothing.
    class DropdownTag < Liquid::Tag
      include ScriptTags

      SYNTAX = /\A(max:(\d+))?\s*(scripts_only|no_scripts)?\z/

      # Dropdowns rendered so far on each page. Keyed by the page object, which
      # Jekyll shares between a page and its layouts; Liquid's registers belong
      # to one template and would number the page and its layout alike.
      PAGE_COUNTS = ObjectSpace::WeakMap.new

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
        return "" unless enabled?(site)

        configuration = Configuration.new(site)
        return "" unless configuration.dropdown_enabled?

        render_mode(configuration, context)
      end

      private

      def validate_markup!
        return if @validated

        @validated = true
        unless (match = @markup.match(SYNTAX))
          raise Liquid::SyntaxError,
                "search_dropdown: invalid syntax. Use {% search_dropdown %}, " \
                "{% search_dropdown max:10 %}, {% search_dropdown scripts_only %}, " \
                "or {% search_dropdown no_scripts %}"
        end

        @max_items = match[2].to_i if match[2]
        raise Liquid::SyntaxError, "search_dropdown: max must be greater than zero" if @max_items && @max_items < 1

        @mode = match[3] || "full"
      end

      def enabled?(site)
        return false if site.nil?

        config_hash = site.config.fetch("client_search", {})
        config_hash != false && config_hash["enabled"] != false
      end

      def render_mode(configuration, context)
        baseurl = context.registers[:site].config["baseurl"].to_s.gsub(%r{\A/+|/+$}, "")
        prefix = baseurl.empty? ? "" : "/#{baseurl}"
        scripts = script_tags(configuration, prefix, "client-search-dropdown.js")
        return scripts if @mode == "scripts_only"

        form_html = build_form(resolve_max(configuration), configuration.labels.for_page(context),
                               next_number(context))
        return form_html if @mode == "no_scripts"

        "#{form_html}\n#{scripts}"
      end

      # 1 for the first dropdown on a page, then 2 and so on: unique on the
      # page and the same in every build.
      def next_number(context)
        page = context.registers[:page] || context
        PAGE_COUNTS[page] = (PAGE_COUNTS[page] || 0) + 1
      end

      def resolve_max(configuration)
        @max_items || configuration.dropdown_max_items
      end

      def build_form(max, text, number)
        input_id = "cs-dropdown-input-#{number}"
        results_id = "cs-dropdown-results-#{number}"
        <<~HTML
          <div class="client-search-dropdown" data-client-search-dropdown>
            <form role="search" autocomplete="off" data-cs-dropdown-form>
              <label class="sr-only" for="#{input_id}">#{text.call('search')}</label>
              <input id="#{input_id}" type="search" name="q" role="combobox"
                     aria-autocomplete="list" aria-haspopup="listbox"
                     placeholder="#{text.call('placeholder')}" autocomplete="off"
                     aria-expanded="false" aria-controls="#{results_id}"
                     data-cs-dropdown-input>
            </form>
            <div id="#{results_id}" role="listbox" aria-label="#{text.call('suggestions')}"
                 aria-hidden="true">
              <ul role="presentation" aria-hidden="true"
                  data-cs-dropdown-results data-max-items="#{max}"></ul>
            </div>
          </div>
        HTML
      end
    end
  end
end

Liquid::Template.register_tag("search_dropdown", Jekyll::ClientSearch::DropdownTag)
