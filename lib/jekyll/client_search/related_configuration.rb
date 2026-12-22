# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Validates related-article output and matching rules.
    class RelatedConfiguration
      DEFAULTS = {
        "enabled" => false,
        "output" => "search-relations.json",
        "same_category" => true,
        "shared_tags" => true,
        "include_parent_domains" => true,
        "semantic" => true,
        "minimum_similarity" => 0.55,
        "max_items" => 5,
        "collections" => nil
      }.freeze

      def initialize(config)
        unless config.is_a?(Hash)
          raise Jekyll::Errors::FatalException,
                "client_search related configuration must be a mapping"
        end

        @values = DEFAULTS.merge(config)
        validate!
      end

      def enabled?
        @values.fetch("enabled") == true
      end

      # The validated settings (defaults merged), e.g. for cache keys.
      def to_h
        @values.dup
      end

      def output
        value = @values.fetch("output").to_s.sub(%r{\A/+}, "")
        normalized = Pathname.new(value).cleanpath.to_s
        return normalized unless value.empty? || normalized == "." || normalized.start_with?("../")

        raise Jekyll::Errors::FatalException,
              "client_search related output must be a relative file path inside the destination"
      end

      def same_category?
        @values.fetch("same_category") == true
      end

      def shared_tags?
        @values.fetch("shared_tags") == true
      end

      def include_parent_domains?
        @values.fetch("include_parent_domains") == true
      end

      def semantic?
        @values.fetch("semantic") == true
      end

      def minimum_similarity
        @values.fetch("minimum_similarity").to_f
      end

      def max_items
        @values.fetch("max_items")
      end

      # Ollama model used for related-article similarity analysis. nil means
      # the site uses the general embedding.model.
      def index_model
        value = @values["index_model"]
        value&.to_s
      end

      # The documents that take part in related articles: all but those marked
      # `search_related: false`. `collections` further limits them by source
      # label (collection names, "pages" for pages); null keeps every source.
      def select(documents)
        sources = @values["collections"]&.map(&:to_s)
        documents.select do |document|
          document["search_related"] != false && (!sources || sources.include?(document["source"]))
        end
      end

      private

      def validate!
        validate_booleans!
        validate_similarity!
        validate_max_items!
        validate_index_model!
        validate_collections!
      end

      def validate_collections!
        sources = @values["collections"]
        return if sources.nil?
        return if sources.is_a?(Array) && !sources.empty? && sources.none? { |s| s.to_s.empty? }

        raise Jekyll::Errors::FatalException,
              "client_search related collections must be a non-empty list or null"
      end

      def validate_index_model!
        return if index_model.nil? || !index_model.empty?

        raise Jekyll::Errors::FatalException,
              "client_search related index_model must not be empty"
      end

      def validate_booleans!
        %w[enabled same_category shared_tags include_parent_domains semantic].each do |key|
          validate_boolean!(key)
        end
      end

      def validate_similarity!
        similarity = @values.fetch("minimum_similarity")
        return if similarity.is_a?(Numeric) && similarity.finite? && similarity.between?(-1, 1)

        raise Jekyll::Errors::FatalException,
              "client_search related minimum_similarity must be finite and between -1 and 1"
      end

      def validate_max_items!
        maximum = max_items
        return if maximum.nil? || (maximum.is_a?(Integer) && maximum.positive?)

        raise Jekyll::Errors::FatalException,
              "client_search related max_items must be a positive integer or null"
      end

      def validate_boolean!(key)
        return if [true, false].include?(@values[key])

        raise Jekyll::Errors::FatalException,
              "client_search related #{key} must be true or false"
      end
    end
  end
end
