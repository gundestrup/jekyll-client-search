# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Which embedding passes a build runs, and over which documents.
    module EmbeddingJobs
      # Fields that only steer display or selection: changing them must not
      # embed a document again.
      UNEMBEDDED_FIELDS = %w[embedding related_embedding type_label search_related].freeze

      private

      # Each job embeds every document once per model into a target field.
      # The index model writes "embedding" (kept when include_in_index); a
      # divergent related model writes "related_embedding" (stripped before
      # the index is emitted). Identical models share a single pass.
      def embedding_jobs(configuration)
        jobs = []
        jobs << index_embedding_job(configuration) if configuration.embedding_include_in_index?
        jobs.concat(related_embedding_jobs(configuration)) if configuration.related_enabled?
        jobs
      end

      # Related-only passes skip documents that related articles leave out.
      def job_documents(documents, configuration, job)
        job[:related_only] ? configuration.related_configuration.select(documents) : documents
      end

      def index_embedding_job(configuration)
        {
          model: configuration.embedding_index_model,
          field: "embedding",
          document_prefix: configuration.embedding_document_prefix,
          identity: configuration.embedding_identity,
          cache_file: IndexCache::CACHE_FILE
        }
      end

      def related_embedding_jobs(configuration)
        return [related_embedding_job("embedding", IndexCache::CACHE_FILE, configuration)] unless
          configuration.embedding_include_in_index?
        return [] if configuration.embedding_related_model == configuration.embedding_index_model

        [related_embedding_job("related_embedding", IndexCache::RELATED_CACHE_FILE, configuration)]
      end

      def related_embedding_job(field, cache_file, configuration)
        {
          model: configuration.embedding_related_model,
          field: field,
          document_prefix: configuration.embedding_related_document_prefix,
          identity: configuration.embedding_related_identity,
          cache_file: cache_file,
          related_only: true
        }
      end
    end
  end
end
