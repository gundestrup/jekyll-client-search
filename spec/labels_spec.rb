# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::ClientSearch::Labels, :unit do
  let(:sets) do
    { "da" => { "search" => "Søg", "read_more" => "Læs mere" }, "de" => { "search" => "Suchen" } }
  end

  it "defaults to English and sends nothing to the browser" do
    labels = described_class.new(nil, nil)
    expect(labels.html("placeholder")).to eq("Search…")
    expect(labels.runtime).to eq({})
  end

  it "applies one set to every language" do
    labels = described_class.new({ "search" => "Søg", "results" => "{count} fund" }, "da")
    expect(labels.html("search", "en")).to eq("Søg")
    expect(labels.runtime).to eq("" => { "results" => "{count} fund" })
  end

  it "picks the page language, then the site language, then English" do
    labels = described_class.new(sets, "da")
    expect(labels.html("search", "de")).to eq("Suchen")
    expect(labels.html("search", "fr")).to eq("Søg")
    expect(labels.html("suggestions", "de")).to eq("Search suggestions")
  end

  it "sends browser texts per language with the site language as default" do
    expect(described_class.new(sets, "da").runtime)
      .to eq("da" => { "read_more" => "Læs mere" }, "" => { "read_more" => "Læs mere" })
  end

  it "escapes HTML" do
    expect(described_class.new({ "search" => '"><b>' }, nil).html("search")).to eq("&quot;&gt;&lt;b&gt;")
  end

  it "rejects anything but known texts" do
    ["Søg", { "serch" => "Søg" }, { "search" => 1 }, { "da" => sets["da"], "search" => "Søg" }].each do |bad|
      expect { described_class.new(bad, nil) }.to raise_error(Jekyll::Errors::FatalException, /labels/)
    end
  end

  it "defines the same browser texts as the runtime script" do
    script = File.read(File.expand_path("../assets/client-search-shared.js", __dir__))
    keys = script[/var LABELS = \{(.*?)\};/m, 1].scan(/^\s+(\w+):/).flatten
    expect(keys).to match_array(described_class::RUNTIME_KEYS)
  end

  it "translates all three tags by page language" do
    config = { "lang" => "da", "client_search" => {
      "related" => { "enabled" => true },
      "labels" => { "da" => { "search" => "Søg", "placeholder" => "Søg her", "suggestions" => "Forslag",
                              "related" => "Relaterede", "related_newest" => "Nyeste" } }
    } }
    site = instance_double(Jekyll::Site, config: config)
    source = "{% search_form no_scripts %}{% search_dropdown no_scripts %}{% related_articles no_scripts %}"
    html = Liquid::Template.parse(source).render!({ "page" => { "lang" => "da" } }, registers: { site: site })
    expect(html).to include(">Søg</button>", 'placeholder="Søg her"', 'aria-label="Forslag"',
                            'data-related-heading="Relaterede"', ">Nyeste</option>")
  end

  it "writes the browser texts to the runtime config" do
    jekyll_build(config: { "lang" => "da", "client_search" => { "labels" => sets } },
                 files: { "_posts/2026-01-01-a.md" => "---\ntitle: A\n---\nText" }) do |site, _output_files|
      page = site.pages.find { |candidate| candidate.url == "/assets/search-runtime-config.js" }
      expect(page.content).to include('"labels":{"da":{"read_more":"Læs mere"}')
    end
  end
end
