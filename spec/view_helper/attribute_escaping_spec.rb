# frozen_string_literal: true

require "spec_helper"

RSpec.describe MetaTags::ViewHelper, "escaping attribute values" do
  # Contains every character that can end an attribute value or start markup.
  payload = %(x" onload="alert(1)" a='b' <script>alert(2)</script> &amp; & '>)
  url = %(https://example.com/?q="><script>alert(1)</script>&x='y'&copy=2&amp;z)

  cases = {
    "canonical link" => {
      tags: {canonical: url},
      expected: [["link", {"rel" => "canonical", "href" => url}]]
    },
    "refresh" => {
      tags: {refresh: payload},
      expected: [["meta", {"http-equiv" => "refresh", "content" => payload}]]
    },
    "charset" => {
      tags: {charset: payload},
      expected: [["meta", {"charset" => payload}]]
    },
    "icon given as a String" => {
      tags: {icon: url},
      expected: [["link", {"rel" => "icon", "type" => "image/x-icon", "href" => url}]]
    },
    "icon given as a Hash" => {
      tags: {icon: {href: url, rel: payload, type: payload, sizes: payload}},
      expected: [["link", {"rel" => payload, "type" => payload, "href" => url, "sizes" => payload}]]
    },
    "alternate given as a Hash" => {
      tags: {alternate: {payload => url}},
      expected: [["link", {"rel" => "alternate", "href" => url, "hreflang" => payload}]]
    },
    "alternate given as an Array" => {
      tags: {alternate: [{href: url, media: payload, type: payload}]},
      expected: [["link", {"rel" => "alternate", "href" => url, "media" => payload, "type" => payload}]]
    },
    "open_search" => {
      tags: {open_search: {href: url, title: payload}},
      expected: [
        ["link", {"rel" => "search", "type" => "application/opensearchdescription+xml", "href" => url, "title" => payload}]
      ]
    },
    "robots targets" => {
      tags: {noindex: payload},
      expected: [["meta", {"name" => payload, "content" => "noindex"}]]
    },
    "robots directives" => {
      tags: {robots: {"max-image-preview": payload}},
      expected: [["meta", {"name" => "robots", "content" => "max-image-preview:#{payload}"}]]
    },
    "Open Graph" => {
      tags: {og: {title: payload, image: [url]}},
      expected: [
        ["meta", {"property" => "og:title", "content" => payload}],
        ["meta", {"property" => "og:image", "content" => url}]
      ]
    },
    "twitter" => {
      tags: {twitter: {card: payload, image: {_: url, alt: payload}}},
      expected: [
        ["meta", {"name" => "twitter:card", "content" => payload}],
        ["meta", {"name" => "twitter:image", "content" => url}],
        ["meta", {"name" => "twitter:image:alt", "content" => payload}]
      ]
    },
    "mirrored Symbol references" => {
      tags: {canonical: url, image_src: payload, og: {url: :canonical, image: :image_src}},
      expected: [
        ["link", {"rel" => "canonical", "href" => url}],
        ["link", {"rel" => "image_src", "href" => payload}],
        ["meta", {"property" => "og:url", "content" => url}],
        ["meta", {"property" => "og:image", "content" => payload}]
      ]
    },
    "itemprop" => {
      tags: {og: {image: {_: url, itemprop: payload}}},
      expected: [["meta", {"property" => "og:image", "content" => url, "itemprop" => payload}]]
    },
    "custom tag names" => {
      tags: {payload => "value", "#{payload}:nested" => {key: "value"}},
      expected: [
        ["meta", {"name" => "#{payload}:nested:key", "content" => "value"}],
        ["meta", {"name" => payload, "content" => "value"}]
      ]
    },
    "custom tag values" => {
      tags: {custom: payload, list: [payload, url]},
      expected: [
        ["meta", {"name" => "custom", "content" => payload}],
        ["meta", {"name" => "list", "content" => payload}],
        ["meta", {"name" => "list", "content" => url}]
      ]
    }
  }

  [:amphtml, :prev, :next, :image_src, :manifest].each do |rel|
    cases["#{rel} link"] = {
      tags: {rel => url},
      expected: [["link", {"rel" => rel.to_s, "href" => url}]]
    }
  end

  # Parses rendered tags and returns each element as [name, attributes],
  # failing if anything but whitespace appears between them, such as text or
  # a comment that escaped an attribute value. Markup that escaped an
  # attribute shows up as an extra element.
  def parse_tags(html)
    Nokogiri::HTML5.fragment(html).children.filter_map do |node|
      next [node.name, node.attributes.transform_values(&:value)] if node.element?

      expect(node.to_html).to match(/\A\s*\z/), "expected only whitespace between tags, got #{node.to_html.inspect}"
      nil
    end
  end

  [true, false].each do |open_meta_tags|
    context "with open_meta_tags = #{open_meta_tags}" do
      before { MetaTags.config.open_meta_tags = open_meta_tags }

      cases.each do |description, test_case|
        it "escapes #{description}" do
          expect(parse_tags(subject.display_meta_tags(test_case[:tags]))).to match_array(test_case[:expected])
        end
      end

      it "drops blank attribute names" do
        # Rails 6.1 through 7.2 render a blank name as a nameless attribute,
        # so its value is parsed as further attributes.
        injection = "/onerror=alert(1)//"
        blank = {"" => injection, " " => injection, "\t" => injection, :" " => injection}
        nested = {data: {" " => injection, :" " => injection}, aria: {"\n": injection}}
        MetaTags.config.title_tag_attributes = blank.merge(nested)

        tags = parse_tags(
          subject.display_meta_tags(
            title: "title",
            icon: blank.merge(nested).merge(href: "/icon.png"),
            alternate: [blank.merge(nested).merge(href: "/fr", hreflang: "fr")]
          )
        )

        expect(tags).to contain_exactly(
          ["title", {}],
          ["link", {"rel" => "icon", "type" => "image/x-icon", "href" => "/icon.png"}],
          ["link", {"rel" => "alternate", "href" => "/fr", "hreflang" => "fr"}]
        )
      end

      it "keeps html_safe values inside their attributes" do
        # Rails escapes only the double quote in html_safe attribute values, so
        # the value is not guaranteed to round-trip, but it must not leave the
        # attribute.
        safe_payload = payload.html_safe

        tags = parse_tags(
          subject.display_meta_tags(
            canonical: safe_payload,
            custom: safe_payload,
            og: {title: safe_payload}
          )
        )

        expect(tags.map { |name, attributes| [name, attributes.keys.sort] }).to contain_exactly(
          ["link", ["href", "rel"]],
          ["meta", ["content", "property"]],
          ["meta", ["content", "name"]]
        )
        expect(tags.map { |_, attributes| attributes["href"] || attributes["content"] })
          .to all(start_with(%(x" onload="alert(1)" a='b' )))
      end
    end
  end
end
