# frozen_string_literal: true

require "spec_helper"

RSpec.describe Jekyll::ClientSearch::DropdownTag, :unit do
  def render_tag(markup, config = {})
    site = instance_double(Jekyll::Site, config: config)
    template = Liquid::Template.parse("{% search_dropdown #{markup} %}")
    template.render!({}, registers: { site: site })
  end

  let(:minisearch_config) do
    { "client_search" => { "enabled" => true, "engine" => "minisearch" } }
  end

  it_behaves_like "a client-search Liquid tag",
                  tag_name: "search_dropdown",
                  form_marker: "data-client-search-dropdown",
                  results_marker: "cs-dropdown-results",
                  tag_asset: "client-search-dropdown.js",
                  extra_markers: ["cs-dropdown-input", 'data-max-items="5"']

  it "renders with max:10 override" do
    html = render_tag("max:10", minisearch_config)
    expect(html).to include('data-max-items="10"')
  end

  it "renders the accessible combobox and named listbox structure" do
    html = render_tag("", minisearch_config)
    input = html.match(/<input\b[^>]*>/).to_s
    results_id = html.match(/<div id="([^"]+)" role="listbox"/)[1]

    expect(input).to include('role="combobox"')
    expect(input).to include('aria-autocomplete="list"')
    expect(input).to include('aria-haspopup="listbox"')
    expect(input).to include("aria-controls=\"#{results_id}\"")
    expect(html).to include('role="listbox" aria-label="Search suggestions"')
    expect(html).to include('aria-hidden="true"')
    expect(html).to include('<ul role="presentation"')
  end

  it "renders nothing when dropdown is disabled" do
    config = { "client_search" => { "enabled" => true, "engine" => "minisearch",
                                    "dropdown" => { "enabled" => false } } }
    html = render_tag("", config)
    expect(html.strip).to eq("")
  end

  describe "ids" do
    let(:dir) { Dir.mktmpdir("client-search-ids") }

    after { FileUtils.rm_rf(dir) }

    def write(path, content)
      file = File.join(dir, path)
      FileUtils.mkdir_p(File.dirname(file))
      File.write(file, "---\n#{content}")
    end

    # Two pages and a post with one layout: the layout has a dropdown, and
    # the page "two" has two more.
    def build
      write("_layouts/base.html", "---\n{% search_dropdown %}{{ content }}")
      write("_layouts/inner.html", "layout: base\n---\n{{ content }}")
      write("one.html", "layout: inner\n---\n")
      write("two.html", "layout: inner\n---\n{% search_dropdown scripts_only %}" \
                        "{% for i in (1..2) %}{% search_dropdown no_scripts %}{% endfor %}")
      write("_posts/2026-01-02-post.html", "layout: inner\n---\n{% search_dropdown no_scripts %}")
      Jekyll::Site.new(Jekyll.configuration("source" => dir, "destination" => "#{dir}/_site",
                                            "quiet" => true, "disable_disk_cache" => true,
                                            "permalink" => "/:title.html")).process
      %w[one two post].to_h { |name| [name, File.read("#{dir}/_site/#{name}.html")] }
    end

    def values(html, attribute)
      html.split(" #{attribute}=\"").drop(1).map { |rest| rest.split('"').first }
    end

    def ids(html) = values(html, "id").sort

    it "are the same in every build" do
      first_build = build

      expect(build).to eq(first_build)
    end

    it "are unique on a page, also between a page and its layout" do
      pages = build

      expect(ids(pages["one"])).to eq(%w[cs-dropdown-input-1 cs-dropdown-results-1])
      expect(ids(pages["two"])).to eq(%w[cs-dropdown-input-1 cs-dropdown-input-2 cs-dropdown-input-3
                                         cs-dropdown-results-1 cs-dropdown-results-2 cs-dropdown-results-3])
      expect(ids(pages["post"]).uniq.length).to eq(4)
    end

    it "connect each label and result list to its own field" do
      html = build["two"]

      expect(values(html, "for") + values(html, "aria-controls")).to match_array(values(html, "id"))
    end
  end

  it "is registered as a safe Liquid tag" do
    expect(Liquid::Template.tags["search_dropdown"]).to eq(described_class)
  end
end
