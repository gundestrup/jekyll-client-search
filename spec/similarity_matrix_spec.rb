# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::ClientSearch::SimilarityMatrix, :unit do
  def direct(first, second)
    dot = first.zip(second).sum { |a, b| a * b }
    dot / (Math.sqrt(first.sum { |v| v * v }) * Math.sqrt(second.sum { |v| v * v }))
  end

  it "scores like a direct cosine similarity, the same in both directions" do
    vectors = [[0.3, 0.1, 0.7], [0.2, 0.9, 0.4], [0.5, 0.5, 0.1]]
    matrix = described_class.new(vectors)

    expect(matrix.between(0, 1)).to eq(direct(vectors[0], vectors[1]))
    expect(matrix.between(1, 0)).to eq(matrix.between(0, 1))
    expect(matrix.between(2, 0)).to eq(direct(vectors[2], vectors[0]))
  end

  it "computes each pair once" do
    matrix = described_class.new([[1.0, 0.0], [0.8, 0.6]])
    allow(matrix).to receive(:compute).and_call_original

    3.times { matrix.between(0, 1) }
    matrix.between(1, 0)

    expect(matrix).to have_received(:compute).once
  end

  it "answers nil for invalid or mismatched vectors and 0.0 for a zero vector" do
    matrix = described_class.new([[1.0, 0.0], nil, [], [1.0, Float::NAN], [1.0, 0.0, 0.0], [0.0, 0.0]])

    expect((1..4).map { |index| matrix.between(0, index) }).to all(be_nil)
    expect(matrix.between(0, 5)).to eq(0.0)
  end
end
