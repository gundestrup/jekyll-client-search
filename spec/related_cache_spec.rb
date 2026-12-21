# frozen_string_literal: true

require "spec_helper"
require "tmpdir"

RSpec.describe Jekyll::ClientSearch::RelatedCache, :unit do
  around do |example|
    Dir.mktmpdir("related-cache") do |dir|
      # A site sets Jekyll::Cache's directory, as in a real build.
      Jekyll::Site.new(Jekyll.configuration("source" => dir, "destination" => File.join(dir, "_site"),
                                            "quiet" => true))
      Jekyll::Cache.clear
      example.run
    end
  end

  let(:configuration) do
    Jekyll::ClientSearch::RelatedConfiguration.new("enabled" => true, "minimum_similarity" => 0.5)
  end

  let(:documents) do
    [
      { "id" => "/a/", "title" => "A", "url" => "/a/", "embedding" => [1.0, 0.0] },
      { "id" => "/b/", "title" => "B", "url" => "/b/", "embedding" => [0.8, 0.6] }
    ]
  end

  before { allow(Jekyll::ClientSearch::RelatedAnalyzer).to receive(:new).and_call_original }

  it "returns the analyzer's result and reuses it while nothing changed" do
    first = described_class.relations(documents, configuration)
    second = described_class.relations(documents.map(&:dup), configuration)

    expect(second).to eq(first)
    expect(first).to eq(Jekyll::ClientSearch::RelatedAnalyzer.new(configuration).analyze(documents))
    expect(Jekyll::ClientSearch::RelatedAnalyzer).to have_received(:new).twice # once cached, once direct
  end

  it "recomputes when a document or a related setting changes" do
    described_class.relations(documents, configuration)
    changed = documents.map(&:dup)
    changed[1]["embedding"] = [0.0, 1.0]
    described_class.relations(changed, configuration)
    stricter = Jekyll::ClientSearch::RelatedConfiguration.new("enabled" => true, "minimum_similarity" => 0.9)
    described_class.relations(documents, stricter)

    expect(Jekyll::ClientSearch::RelatedAnalyzer).to have_received(:new).exactly(3).times
  end
end
