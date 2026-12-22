# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Normalizes Jekyll documents and pages into the flat hash shape that the
    # search index JSON emits.
    #
    # Front matter switches: `search: false` leaves a document out of the
    # index, `search_type` names its kind for the result label (default: by
    # source) and `search_related: false` keeps it out of related articles.
    class DocumentBuilder
      DEFAULT_TYPES = { "posts" => "article", "pages" => "page" }.freeze

      # @param type_labels [Hash, false] label overrides by type; false omits
      #   the label
      def initialize(type_labels = {})
        @type_labels = type_labels
      end

      def from_document(document, source: nil, passthrough_fields: [])
        url = document.url.to_s
        data = document.data
        return if url.empty? || data["search"] == false

        core_fields(document, data, url)
          .compact
          .merge("source" => source, "type_label" => type_label(data, source))
          .merge(passthrough(data, passthrough_fields))
          .merge("search_related" => (false if data["search_related"] == false))
          .compact
      end

      private

      def type_label(data, source)
        return if @type_labels == false

        type = (data["search_type"] || DEFAULT_TYPES.fetch(source.to_s, source)).to_s
        return if type.empty?

        @type_labels.fetch(type) { type.tr("_-", "  ").capitalize }
      end

      def core_fields(document, data, url)
        {
          "id" => url,
          "title" => clean(data["title"] || "Untitled"),
          "url" => url,
          "excerpt" => clean(data["excerpt"] || excerpt_for(document)),
          "content" => clean(document.content),
          "categories" => normalize_list(data["categories"]),
          "tags" => normalize_list(data["tags"]),
          "date" => normalized_date(document),
          "date_timestamp" => normalized_timestamp(document)
        }
      end

      def passthrough(data, fields)
        fields.each_with_object({}) do |(source, target), result|
          value = data[source]
          next if value.nil?
          next if value.is_a?(String) && value.empty?

          result[target] = value
        end
      end

      def excerpt_for(document)
        document.excerpt if document.respond_to?(:excerpt)
      end

      def normalize_list(value)
        Array(value).compact.map { |item| clean(item) }.reject(&:empty?).uniq
      end

      def normalized_date(document)
        value = document.data["date"] || document.date if document.respond_to?(:date)
        return if value.nil? || value.to_s.empty?

        value.respond_to?(:iso8601) ? value.iso8601 : value.to_s
      end

      def normalized_timestamp(document)
        date = normalized_date(document)
        date ? Time.iso8601(date).to_i : nil
      rescue ArgumentError
        nil
      end

      def clean(value)
        cleaned = value.to_s
                       .gsub(%r{<script\b[^>]*>.*?</script[^>]*>}mi, " ")
                       .gsub(%r{<style\b[^>]*>.*?</style[^>]*>}mi, " ")
                       .gsub(/\{%.*?%\}/m, " ")
                       .gsub(/\{\{.*?\}\}/m, " ")
                       .gsub(/!\[[^\]]*\]\([^)]*\)/, " ")
                       .gsub(/<[^>]+>/, " ")
                       .gsub(/[`*_>#\[\]()]/, " ")
                       .gsub(/\s+/, " ")
                       .gsub(/\s+([,.!?;:])/, '\\1')
                       .strip
        CGI.unescapeHTML(cleaned)
      end
    end
  end
end
