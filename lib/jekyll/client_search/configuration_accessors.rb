# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Exposes auxiliary generated-runtime settings through Configuration.
    module ConfigurationAccessors
      def live_search_config
        @live_search.to_h(engine: engine)
      end

      # Labels by result type: the built-in types in the site's language and
      # the site's own names. False shows no labels.
      def type_labels
        labels = @values["type_labels"]
        return false if labels == false
        return @labels.types if labels.nil?
        return @labels.types.merge(labels.transform_keys(&:to_s)) if labels.is_a?(Hash)

        raise Jekyll::Errors::FatalException,
              "client_search type_labels must be a mapping or false"
      end

      # The gem's own texts, translated by +client_search.labels+.
      attr_reader :labels

      def related_enabled?
        @related.enabled?
      end

      def related_output
        @related.output
      end

      def related_configuration
        @related
      end

      # The Ollama model whose vectors are written into the search index and
      # must match the browser query embedder's vector space. Defaults to
      # embedding.model; override with semantic.index_model.
      def embedding_index_model
        @semantic.index_model || embedding_model
      end

      # The Ollama model used for related-article similarity analysis.
      # Defaults to embedding.model; override with related.index_model.
      def embedding_related_model
        @related.index_model || embedding_model
      end

      def query_embedder_type
        @query_embedder.type
      end

      def query_embedder_model
        @query_embedder.model
      end

      def query_embedder_asset
        @query_embedder.asset
      end

      def query_embedder_assets
        @query_embedder.assets
      end

      def query_embedder_config_json
        @query_embedder.to_json
      end

      def dropdown_enabled?
        @dropdown.enabled?
      end

      def dropdown_max_items
        @dropdown.max_items
      end

      def dropdown_config
        @dropdown.to_h
      end
    end
  end
end
