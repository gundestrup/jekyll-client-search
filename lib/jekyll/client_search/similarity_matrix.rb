# frozen_string_literal: true

module Jekyll
  module ClientSearch
    # Cosine similarity between document vectors, computed once per pair.
    #
    # Each vector is validated and its norm computed once, not once per pair,
    # and the score of A→B is reused for B→A. The arithmetic per pair is the
    # same as a direct `dot / (norm(a) * norm(b))`, so scores are identical.
    class SimilarityMatrix
      # @param vectors [Array<Array<Numeric>, nil>] one vector per document;
      #   invalid entries (not an array, empty, non-finite values) score nil
      def initialize(vectors)
        @vectors = vectors.map { |vector| valid_vector?(vector) ? vector : nil }
        @norms = @vectors.map { |vector| vector && Math.sqrt(vector.sum { |value| value * value }) }
        @scores = {}
      end

      # @return [Float, nil] the similarity of the two documents, or nil when
      #   either vector is invalid or their lengths differ
      def between(first, second)
        key = first < second ? [first, second] : [second, first]
        return @scores[key] if @scores.key?(key)

        @scores[key] = compute(first, second)
      end

      private

      def compute(first, second)
        a = @vectors[first]
        b = @vectors[second]
        return unless a && b && a.length == b.length

        dot = (0...a.length).sum { |index| a[index] * b[index] }
        denominator = @norms[first] * @norms[second]
        denominator.zero? ? 0.0 : dot / denominator
      end

      def valid_vector?(vector)
        return false unless vector.is_a?(Array)
        return false if vector.empty?

        vector.all? { |value| value.is_a?(Numeric) && value.finite? }
      end
    end
  end
end
