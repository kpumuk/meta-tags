# frozen_string_literal: true

require "spec_helper"

RSpec.describe MetaTags::ViewHelper do
  describe "displaying title" do
    it "does not display title if blank" do
      expect(subject.display_meta_tags).to eq("")
      subject.title("")
      expect(subject.display_meta_tags).to eq("")
    end

    it "does not render :lowercase without a title" do
      expect(subject.display_meta_tags(lowercase: true)).to eq("")
    end

    it "does not render :lowercase with a blank title" do
      expect(subject.display_meta_tags(title: "", lowercase: true)).to eq("")
    end

    it "preserves site casing when :lowercase has no page title" do
      expect(subject.display_meta_tags(site: "someSite", lowercase: true)).to eq("<title>someSite</title>")
    end

    it "uses website name if title is empty" do
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite</title>")
      end
    end

    it 'displays title when "title" used' do
      subject.title("someTitle")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle</title>")
      end
    end

    it "reads the current title when omitted or explicitly nil" do
      expect(subject.title).to eq("")
      expect(subject.title(nil)).to eq("")

      subject.title("Saved title")

      expect(subject.title).to eq("Saved title")
      expect(subject.title(nil)).to eq("Saved title")
    end

    it "returns a headline for nil without changing stored metadata" do
      subject.set_meta_tags(title: "Saved title", description: "Saved description")
      metadata = subject.meta_tags.meta_tags.deep_dup

      expect(subject.title(nil, "Heading")).to eq("Heading")
      expect(subject.meta_tags.meta_tags).to eq(metadata)
    end

    it 'displays title only when "site" is empty' do
      subject.title("someTitle")
      expect(subject.display_meta_tags).to eq("<title>someTitle</title>")
    end

    it 'displays title when "set_meta_tags" is used' do
      subject.set_meta_tags(title: "someTitle")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle</title>")
      end
    end

    it 'escapes the title when "set_meta_tags" is used' do
      subject.set_meta_tags(title: "someTitle & somethingElse")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle &amp; somethingElse</title>")
      end
    end

    it 'escapes a very long title when "set_meta_tags" is used' do
      subject.set_meta_tags(title: "Kombucha kale chips forage try-hard & green juice. IPhone marfa PBR&B venmo listicle, irony kitsch thundercats.")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | Kombucha kale chips forage try-hard &amp; green juice. IPhone</title>")
      end
    end

    it "strips tags in the title" do
      subject.set_meta_tags(title: "<b>hackxor</b>")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | hackxor</title>")
      end
    end

    it "drops script and style contents from the title and site" do
      subject.set_meta_tags(title: "<script>var x = 1;</script>Page", site: "Site<style>b{}</style>")
      subject.display_meta_tags.tap do |meta|
        expect(meta).to eq("<title>Site | Page</title>")
      end
    end

    it "strips tags from very long titles" do
      subject.set_meta_tags(title: "Kombucha <b>kale</b> chips forage try-hard & green juice. IPhone marfa PBR&B venmo listicle, irony kitsch thundercats.")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | Kombucha kale chips forage try-hard &amp; green juice. IPhone</title>")
      end
    end

    it "displays custom title if given" do
      subject.title("someTitle")
      subject.display_meta_tags(site: "someSite", title: "defaultTitle").tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle</title>")
      end
    end

    it "uses website before page by default" do
      subject.display_meta_tags(site: "someSite", title: "someTitle").tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle</title>")
      end
    end

    it "strips markup from titles returned in the view" do
      expect(subject.title("<b>someTitle</b>")).to eq("someTitle")
      subject.display_meta_tags(site: "someSite").tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle</title>")
      end
    end

    it "normalizes the site fallback without changing stored metadata" do
      subject.set_meta_tags(site: " <b>Example &amp; Co</b> ", lowercase: true)
      metadata = subject.meta_tags.meta_tags.deep_dup

      expect(subject.title).to eq("Example &amp; Co")
      expect(subject.title).to eq("Example &amp; Co")
      expect(subject.meta_tags.meta_tags).to eq(metadata)
      expect(subject.title("")).to eq("Example &amp; Co")
      expect(subject.meta_tags[:site]).to eq(" <b>Example &amp; Co</b> ")
    end

    it "uses page before website if :reverse" do
      subject.display_meta_tags(site: "someSite", title: "someTitle", reverse: true).tap do |meta|
        expect(meta).to eq("<title>someTitle | someSite</title>")
      end
    end

    it "is lowercase if :lowercase" do
      subject.display_meta_tags(site: "someSite", title: "someTitle", lowercase: true).tap do |meta|
        expect(meta).to eq("<title>someSite | sometitle</title>")
      end
    end

    it "lowercases decoded title text without changing entity symbols" do
      expect(subject.display_meta_tags(title: "<b>&#65; &Dagger;</b>", lowercase: true))
        .to eq("<title>a ‡</title>")
      expect(subject.display_title(title: "<b>&#65; &Dagger;</b>", lowercase: true)).to eq("a ‡")
    end

    it "lowercases decoded title arrays without changing their input" do
      markup = (+"<b>&#65; &#x42; &Dagger; &Prime;</b>").freeze
      escaped = (+"&lt;B&gt; A ‡ ″ &amp; &Aacute;").freeze
      title = [markup, double(to_str: escaped)].freeze

      expect(subject.display_meta_tags(site: "SomeSite", title: title, lowercase: true))
        .to eq("<title>SomeSite | a b ‡ ″ | &lt;b&gt; a ‡ ″ &amp; á</title>")
      expect(markup).to eq("<b>&#65; &#x42; &Dagger; &Prime;</b>")
      expect(escaped).to eq("&lt;B&gt; A ‡ ″ &amp; &Aacute;")
    end

    it "truncates lowercased decoded title text" do
      MetaTags.config.title_limit = 4

      expect(subject.display_meta_tags(title: "&#65;BCDE", lowercase: true)).to eq("<title>abcd</title>")
    end

    it "does not change original title string" do
      title = "TITLE"
      subject.display_meta_tags(title: title, lowercase: true).tap do |meta|
        expect(meta).to eq("<title>title</title>")
      end
      expect(title).to eq("TITLE")
    end

    it "keeps separate page and full title budgets for plain text" do
      MetaTags.config.title_limit = 14

      meta = subject.display_meta_tags(
        site: "Store", title: "Autumn Sale", lowercase: true,
        og: {title: :title}, twitter: {title: :full_title}
      )

      expect(meta).to have_tag("title", text: "Store | autumn")
      expect(meta).to have_tag("meta", with: {property: "og:title", content: "autumn sale"})
      expect(meta).to have_tag("meta", with: {name: "twitter:title", content: "Store | autumn"})
    end

    it "escapes quotes and greater-than signs even in HTML-safe plain text" do
      title = '"Sale" > Stock'.html_safe.freeze
      separator = ">".html_safe.freeze

      expect(subject.display_meta_tags(site: "Store", title: title, separator: separator))
        .to eq("<title>Store &gt; &quot;Sale&quot; &gt; Stock</title>")
      expect(title).to eq('"Sale" > Stock')
      expect(separator).to eq(">")
    end

    it "lowercases a frozen title string" do
      title = (+"TITLE").freeze

      expect(subject.display_meta_tags(title: title, lowercase: true)).to eq("<title>title</title>")
      expect(title).to eq("TITLE")
    end

    it "uses custom separator when :separator specified" do
      subject.title("someTitle")
      subject.display_meta_tags(site: "someSite", separator: "-").tap do |meta|
        expect(meta).to eq("<title>someSite - someTitle</title>")
      end
      subject.display_meta_tags(site: "someSite", separator: ":").tap do |meta|
        expect(meta).to eq("<title>someSite : someTitle</title>")
      end
      subject.display_meta_tags(site: "someSite", separator: "&amp;").tap do |meta|
        expect(meta).to eq("<title>someSite &amp;amp; someTitle</title>")
      end
      subject.display_meta_tags(site: "someSite", separator: "&").tap do |meta|
        expect(meta).to eq("<title>someSite &amp; someTitle</title>")
      end
      subject.display_meta_tags(site: "someSite", separator: "&amp;".html_safe).tap do |meta|
        expect(meta).to eq("<title>someSite &amp; someTitle</title>")
      end
      subject.display_meta_tags(site: "someSite:", separator: false).tap do |meta|
        expect(meta).to eq("<title>someSite:someTitle</title>")
      end
    end

    it "uses custom prefix and suffix if available" do
      subject.display_meta_tags(site: "someSite", title: "someTitle", prefix: " -", suffix: "- ").tap do |meta|
        expect(meta).to eq("<title>someSite -|- someTitle</title>")
      end
    end

    it "collapses prefix if false" do
      subject.display_meta_tags(site: "someSite", title: "someTitle", prefix: false).tap do |meta|
        expect(meta).to eq("<title>someSite| someTitle</title>")
      end
    end

    it "collapses suffix if false" do
      subject.display_meta_tags(site: "someSite", title: "someTitle", suffix: false).tap do |meta|
        expect(meta).to eq("<title>someSite |someTitle</title>")
      end
    end

    it "uses all custom options if available" do
      subject.display_meta_tags(
        site: "someSite",
        title: "someTitle",
        prefix: " -",
        suffix: "+ ",
        separator: ":",
        lowercase: true,
        reverse: true
      ).tap do |meta|
        expect(meta).to eq("<title>sometitle -:+ someSite</title>")
      end
    end

    it "allows Arrays in title" do
      subject.display_meta_tags(site: "someSite", title: ["someTitle", "anotherTitle"]).tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle | anotherTitle</title>")
      end
    end

    it "allows Arrays in title with :lowercase" do
      subject.display_meta_tags(site: "someSite", title: ["someTitle", "anotherTitle"], lowercase: true).tap do |meta|
        expect(meta).to eq("<title>someSite | sometitle | anothertitle</title>")
      end
    end

    it "lowercases Arrays of objects that respond to #to_str in order" do
      titles = [double(to_str: "FiRsT"), double(to_str: "SeCoNd")]

      subject.display_meta_tags(site: "someSite", title: titles, lowercase: true).tap do |meta|
        expect(meta).to eq("<title>someSite | first | second</title>")
      end
    end

    it "treats nil as an empty string" do
      subject.display_meta_tags(title: nil).tap do |meta|
        expect(meta).not_to have_tag("title")
      end
    end

    it "allows objects that respond to #to_str" do
      title = double(to_str: "someTitle")
      subject.display_meta_tags(site: "someSite", title: title).tap do |meta|
        expect(meta).to eq("<title>someSite | someTitle</title>")
      end
    end

    it "cleans and lowercases objects that respond to #to_str without changing their string" do
      string = "<b>MiXeD</b>"
      title = double(to_str: string)

      expect(subject.display_meta_tags(title: title, lowercase: true)).to eq("<title>mixed</title>")
      expect(string).to eq("<b>MiXeD</b>")
    end

    it "fails when title is not a String-like object" do
      skip("Fails RBS") if ENV["RBS_TEST_TARGET"]

      expect {
        subject.display_meta_tags(site: "someSite", title: 5)
      }.to raise_error ArgumentError, "Expected a string or an object that implements #to_str"
    end

    it "fails consistently when lowercasing a title that is not String-like" do
      skip("Fails RBS") if ENV["RBS_TEST_TARGET"]

      expect {
        subject.display_meta_tags(site: "someSite", title: 5, lowercase: true)
      }.to raise_error ArgumentError, "Expected a string or an object that implements #to_str"
    end

    it "builds title in reverse order if :reverse" do
      subject.display_meta_tags(
        site: "someSite",
        title: ["someTitle", "anotherTitle"],
        prefix: " -",
        suffix: "+ ",
        separator: ":",
        reverse: true
      ).tap do |meta|
        expect(meta).to eq("<title>anotherTitle -:+ someTitle -:+ someSite</title>")
      end
    end

    it "minifies the output when asked to" do
      subject.display_meta_tags(title: "hello", description: "world").tap do |meta|
        expect(meta).to eq("<title>hello</title>\n<meta name=\"description\" content=\"world\">")
      end

      MetaTags.config.minify_output = true
      subject.display_meta_tags(title: "hello", description: "world").tap do |meta|
        expect(meta).to eq("<title>hello</title><meta name=\"description\" content=\"world\">")
      end
    end

    it "renders additional HTML attributes when configured" do
      MetaTags.config.title_tag_attributes = {id: "page-title", data: {testid: "test-title"}}
      subject.display_meta_tags(title: "hello").tap do |meta|
        expect(meta).to eq("<title id=\"page-title\" data-testid=\"test-title\">hello</title>")
      end
    end

    it "renders date and time HTML attributes when configured" do
      time = Time.utc(2026, 11, 18, 1, 2, 3)
      date = Date.new(2026, 11, 18)
      date_time = DateTime.new(2026, 11, 18, 1, 2, 3)
      zoned_time = time.in_time_zone("America/Toronto")
      attributes = {
        "data-time" => time,
        "data-date" => date,
        "data-date-time" => date_time,
        "data-zoned-time" => zoned_time,
        :data => {time_json: time, date_json: date, date_time_json: date_time, zoned_time_json: zoned_time}.freeze
      }.freeze

      MetaTags.config.title_tag_attributes = attributes

      expect(subject.display_meta_tags(title: "Event")).to eq(
        "<title " \
        "data-time=\"2026-11-18T01:02:03Z\" " \
        "data-date=\"2026-11-18\" " \
        "data-date-time=\"2026-11-18T01:02:03+00:00\" " \
        "data-zoned-time=\"2026-11-17T20:02:03-05:00\" " \
        "data-time-json=\"&quot;2026-11-18T01:02:03.000Z&quot;\" " \
        "data-date-json=\"&quot;2026-11-18&quot;\" " \
        "data-date-time-json=\"&quot;2026-11-18T01:02:03.000+00:00&quot;\" " \
        "data-zoned-time-json=\"&quot;2026-11-17T20:02:03.000-05:00&quot;\">Event</title>"
      )
      expect(MetaTags.config.title_tag_attributes).to be(attributes)
      expect(attributes["data-time"]).to be(time)
    end
  end

  describe ".display_title" do
    it "displays custom title if given" do
      subject.title("someTitle")
      subject.display_title(site: "someSite", title: "defaultTitle").tap do |meta|
        expect(meta).to eq("someSite | someTitle")
      end
    end
  end
end
