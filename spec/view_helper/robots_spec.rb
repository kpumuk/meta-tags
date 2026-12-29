# frozen_string_literal: true

require "spec_helper"

RSpec.describe MetaTags::ViewHelper, "displaying robots meta tags" do
  [:robots, :googlebot, :bingbot].each do |bot|
    it "preserves scalar custom values for :#{bot}" do
      expect(subject.display_meta_tags(bot => "noindex, nofollow, nojokes"))
        .to eq(%(<meta name="#{bot}" content="noindex, nofollow, nojokes">))
    end

    it "preserves array custom values for :#{bot}" do
      expect(subject.display_meta_tags(bot => ["noindex", "nofollow"]))
        .to eq(<<~HTML.chomp)
          <meta name="#{bot}" content="noindex">
          <meta name="#{bot}" content="nofollow">
        HTML
    end
  end

  it "renders valued and valueless directives while omitting disabled directives" do
    expect(
      subject.display_meta_tags(
        robots: {indexifembedded: nil, "max-snippet": -1, nosnippet: false},
        googlebot: {nosnippet: true, unavailable_after: "2026-12-31", noimageindex: false},
        bingbot: {noimageindex: nil, "max-image-preview": "large", nosnippet: false}
      )
    ).to eq(<<~HTML.chomp)
      <meta name="robots" content="indexifembedded, max-snippet:-1">
      <meta name="googlebot" content="nosnippet, unavailable_after:2026-12-31">
      <meta name="bingbot" content="noimageindex, max-image-preview:large">
    HTML
  end

  it "displays meta tags specified with :robots" do
    subject.display_meta_tags(robots: {"max-snippet": -1}).tap do |meta|
      expect(meta).to have_tag("meta", with: {content: "max-snippet:-1", name: "robots"})
    end
  end

  it "displays meta tags specified with :googlebot" do
    subject.display_meta_tags(googlebot: {unavailable_after: "2020-09-21"}).tap do |meta|
      expect(meta).to have_tag("meta", with: {content: "unavailable_after:2020-09-21", name: "googlebot"})
    end
  end

  it "displays meta tags specified with :bingbot" do
    subject.display_meta_tags(bingbot: {"max-image-preview": "large"}).tap do |meta|
      expect(meta).to have_tag("meta", with: {content: "max-image-preview:large", name: "bingbot"})
    end
  end

  it "displays multiple custom robots tags in a hash" do
    subject.display_meta_tags(robots: {"max-snippet": -1, "max-video-preview": -1}).tap do |meta|
      expect(meta).to have_tag("meta", with: {content: "max-snippet:-1, max-video-preview:-1", name: "robots"})
    end
  end

  it "displays custom robots tags along with noindex" do
    subject.noindex(true)
    expect(subject.display_meta_tags(robots: {"max-snippet": -1, "max-video-preview": -1}))
      .to eq('<meta name="robots" content="noindex, max-snippet:-1, max-video-preview:-1">')
  end

  it "merges bot-specific directives with helper-based robots directives" do
    subject.set_meta_tags(noindex: "googlebot", googlebot: {unavailable_after: "2026-12-31"})
    expect(subject.display_meta_tags)
      .to eq('<meta name="googlebot" content="noindex, unavailable_after:2026-12-31">')
  end

  it "preserves the legacy extraction contract for dedicated and scalar values" do
    dedicated = MetaTags::MetaTagsCollection.new
    dedicated.update(noindex: true)
    expect(dedicated.extract_robots).to eq("robots" => "noindex")

    scalar = MetaTags::MetaTagsCollection.new
    scalar.update(robots: "noindex")
    expect(scalar.extract_robots).to eq({})
    expect(scalar[:robots]).to eq("noindex")
  end

  it "keeps scalar custom robots in generic rendering order with configured attributes" do
    MetaTags.config.property_tags.push(:robots)
    MetaTags.config.skip_canonical_links_on_noindex = true

    expect(
      subject.display_meta_tags(
        canonical: "https://example.test/page",
        robots: "noindex",
        alternate: {en: "/en"}
      )
    )
      .to eq(<<~HTML.chomp)
        <link rel="canonical" href="https://example.test/page">
        <link rel="alternate" href="/en" hreflang="en">
        <meta property="robots" content="noindex">
      HTML
  end

  [
    [:Robots, "Robots", %(<link rel="canonical" href="https://example.test/page">\n<meta property="Robots" content="noindex">)],
    [:robots, "Robots", '<meta name="Robots" content="noindex">'],
    ["Googlebot", :googlebot, '<meta name="googlebot" content="noindex">']
  ].each do |property_tag, key, expected|
    it "matches the configured #{property_tag.inspect} property against the #{key.inspect} key spelling" do
      MetaTags.config.property_tags.push(property_tag)
      MetaTags.config.skip_canonical_links_on_noindex = true

      expect(subject.display_meta_tags(:canonical => "https://example.test/page", key => "noindex")).to eq(expected)
    end
  end

  it "omits blank structured directives" do
    expect(subject.display_meta_tags(robots: {"" => nil})).to eq("")
    expect(subject.display_meta_tags(robots: {"" => "value"})).to eq("")
    expect(subject.display_meta_tags(robots: {"   " => true})).to eq("")
    expect(subject.display_meta_tags(robots: {"" => nil, "   " => true, "max-snippet" => -1}))
      .to eq('<meta name="robots" content="max-snippet:-1">')
    expect(subject.display_meta_tags(robots: {"max-snippet" => -1, "" => true, "max-video-preview" => 0}))
      .to eq('<meta name="robots" content="max-snippet:-1, max-video-preview:0">')
  end

  [:robots, :googlebot, :bingbot].each do |bot|
    it "omits blank structured directive keys with values for :#{bot}" do
      directives = {"" => "value", :" " => nil, "max-snippet" => -1}.freeze

      expect(subject.display_meta_tags(bot => directives))
        .to eq(%(<meta name="#{bot}" content="max-snippet:-1">))
      expect(directives).to eq("" => "value", :" " => nil, "max-snippet" => -1)
    end
  end
end
