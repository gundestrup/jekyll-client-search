# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Reuses the related-articles result between builds.
    #
    # The result depends only on the documents (with their vectors), the
    # related settings and the analyzer code, so it is stored in Jekyll's
    # disk cache (`.jekyll-cache`, emptied by `jekyll clean`) under a SHA-256
    # of all three. Comparing every document pair is the slow part of a build;
    # an unchanged site skips it.
    module RelatedCache
      CACHE_NAME = "Jekyll::ClientSearch::RelatedAnalyzer"
      CODE_DIGEST = Digest::SHA256.hexdigest(
        %w[related_analyzer.rb similarity_matrix.rb].map { |name| File.read(File.join(__dir__, name)) }.join
      )

      module_function

      # @return [Hash] the related-articles data for these documents
      def relations(documents, related_configuration)
        Jekyll::Cache.new(CACHE_NAME).getset(key(documents, related_configuration)) do
          RelatedAnalyzer.new(related_configuration).analyze(documents)
        end
      end

      def key(documents, related_configuration)
        Digest::SHA256.hexdigest(JSON.generate([CODE_DIGEST, related_configuration.to_h, documents]))
      end
    end
  end
end
