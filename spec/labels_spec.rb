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
    expect(labels.runtime["en"]).to eq("results" => "{count} fund")
    expect(labels.runtime[""]).to include("results" => "{count} fund", "read_more" => "Læs mere")
  end

  it "picks the page language, then the site language, then English" do
    labels = described_class.new(sets, "da")
    expect(labels.html("search", "de")).to eq("Suchen")
    expect(labels.html("search", "ja")).to eq("Søg")
    expect(labels.html("search", "en")).to eq("Search")
    expect(labels.html("suggestions", "de")).to eq("Suchvorschläge")
  end

  it "sends browser texts per language with the site language as default" do
    runtime = described_class.new(sets, "da").runtime
    expect(runtime.keys).to contain_exactly("en", "de", "")
    expect(runtime["en"]).to be_empty
    expect(runtime["de"]).to include("read_more" => "Weiterlesen")
    expect(runtime[""].keys).to match_array(described_class::RUNTIME_KEYS)
  end

  it "has complete translations" do
    expect(Jekyll::I18nFlow::LocaleCheck.new(described_class::CATALOG).problems).to be_empty
  end

  it "keeps {count} in every translation that has it in English" do
    described_class::CATALOG.languages.each do |lang|
      texts = described_class::CATALOG.locale(lang)
      expect(texts.select { |_key, text| text.include?("{count}") }.keys)
        .to match_array(%w[result results min_chars]), lang
    end
  end

  it "ships Danish without any configuration" do
    labels = described_class.new(nil, "da_DK")
    expect(labels.html("search")).to eq("Søg")
    expect(labels.html("search", "en-GB")).to eq("Search")
    expect(labels.types).to eq("article" => "Artikel", "page" => "Side")
  end

  it "ships Spanish, German and French" do
    texts = %w[es de-AT fr_CA].map { |lang| described_class.new(nil, lang).html("related") }
    expect(texts).to eq(["Artículos relacionados", "Verwandte Artikel", "Articles similaires"])
  end

  it "ships Arabic, Hindi and Chinese" do
    texts = %w[ar-EG hi zh_CN].map { |lang| described_class.new(nil, lang).html("related") }
    expect(texts).to eq(["مقالات ذات صلة", "संबंधित लेख", "相关文章"])
  end

  { "ar" => /\p{Arabic}/, "hi" => /\p{Devanagari}/, "zh" => /\p{Han}/ }.each do |lang, script|
    it "has every #{lang} text in the language's own script" do
      expect(described_class::CATALOG.locale(lang).values).to all(match(script))
    end
  end

  # The browser only knows "one" and "more"; Arabic has six forms. Its texts
  # name what is counted first ("number of results: 3"), which fits any number.
  it "puts Arabic numbers last, where they need no plural forms" do
    texts = described_class::CATALOG.locale("ar").values_at("result", "results", "min_chars")
    expect(texts).to all(match(/: \{count\}\.?\z/))
  end

  it "falls back to English when neither language has texts" do
    expect(described_class.new(nil, "ja").html("search", "ko")).to eq("Search")
  end

  it "sends the browser only languages the site uses" do
    labels = described_class.new(nil, nil)
    expect(labels.runtime([nil, "en", "ja"])).to eq({})
    expect(labels.runtime(["da", "da", false]).keys).to contain_exactly("da", "")
    expect(labels.runtime(["da"])).to include("da" => include("read_more" => "Læs mere"), "" => {})
  end

  it "keeps a site's own Danish texts and fills the rest in Danish" do
    own = { "no_results" => "Ingen resultater.", "loading" => "Vent…" }
    expect(described_class.new(own, "da").runtime[""])
      .to include(own.merge("embedding_query" => "Behandler søgningen…"))
  end

  it "escapes HTML" do
    expect(described_class.new({ "search" => '"><b>' }, nil).html("search")).to eq("&quot;&gt;&lt;b&gt;")
  end

  it "rejects anything but known texts" do
    ["Søg", { "serch" => "Søg" }, { "type_page" => "Side" }, { "search" => 1 },
     { "da" => sets["da"], "search" => "Søg" }].each do |bad|
      expect { described_class.new(bad, nil) }.to raise_error(Jekyll::Errors::FatalException, /labels/)
    end
  end

  it "has the same English texts as the runtime script" do
    script = File.read(File.expand_path("../assets/client-search-shared.js", __dir__))
    lines = script[/var LABELS = \{(.*?)\};/m, 1].lines
    copy = lines.filter_map { |line| line.strip.delete_suffix(",").split(": ", 2) if line.include?(": ") }
                .to_h { |key, text| [key, JSON.parse(text)] }
    expect(copy).to eq(described_class::ENGLISH.slice(*described_class::RUNTIME_KEYS))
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
      expect(page.content).to include('"":{"read_more":"Læs mere"')
    end
  end

  it "follows the page language through layouts in a Danish and English site" do
    form = "{% search_form no_scripts %}"
    jekyll_build(
      config: { "lang" => "da", "client_search" => { "include_pages" => true } },
      files: { "_layouts/default.html" => "{{ content }}|#{form}",
               "index.html" => "---\ntitle: Hjem\nlayout: default\n---\n#{form}",
               "en.html" => "---\ntitle: Home\nlayout: default\nlang: en\n---\n#{form}",
               "_posts/2026-01-01-a.md" => "---\ntitle: A\n---\nTekst" }
    ) do |site, _output_files|
      pages = site.pages.to_h { |page| [page.url, page.output] }
      expect(pages.fetch("/").scan(">Søg</button>").size).to eq(2)
      expect(pages.fetch("/en.html").scan(">Search</button>").size).to eq(2)

      index = JSON.parse(site.pages.find { |page| page.url == "/search-index.json" }.content)
      expect(index.map { |entry| entry["type_label"] }.uniq).to contain_exactly("Artikel", "Side")
    end
  end

  it "changes nothing for a site without a language" do
    jekyll_build(files: { "_posts/2026-01-01-a.md" => "---\ntitle: A\n---\nText" }) do |site, _output_files|
      page = site.pages.find { |candidate| candidate.url == "/assets/search-runtime-config.js" }
      expect(page.content).not_to include('"labels"')
    end
  end
end
