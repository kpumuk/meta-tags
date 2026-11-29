# frozen_string_literal: true

require "spec_helper"

RSpec.describe MetaTags::TextNormalizer, ".normalize_title" do
  context "when site_title is blank" do
    it "returns title when site_title is blank" do
      expect(subject.normalize_title(nil, "title", "-")).to eq("title")
      expect(subject.normalize_title("", "title", "-")).to eq("title")
    end

    it "joins title parts with separator" do
      expect(subject.normalize_title("", %w[title subtitle], "-")).to eq("title-subtitle")
    end

    it "reverses title parts when reverse is true" do
      expect(subject.normalize_title("", %w[title subtitle], "-", reverse: true)).to eq("subtitle-title")
    end

    it "does not truncate title when limit is equal to the title length" do
      title = "b" * MetaTags.config.title_limit
      expect(subject.normalize_title("", title, "-")).to eq(title)
    end

    it "truncates title when limit is reached" do
      title = "b" * (MetaTags.config.title_limit + 20)
      expect(subject.normalize_title("", title, "-")).to eq("b" * MetaTags.config.title_limit)
    end

    it "truncates last part of the title when reverse is true" do
      title = [
        "a" * (MetaTags.config.title_limit - 20),
        "b" * 40
      ]
      expect(subject.normalize_title("", title, "-", reverse: true))
        .to eq("#{"b" * 40}-#{"a" * (MetaTags.config.title_limit - 41)}")
    end
  end

  it "parses the site title and each title segment up to the 2,048th \"<\"" do
    # The default title limit of 70 parses up to the 2,048th "<" of each value.
    value = "<b>Site</b>#{"<br>" * 2046}<b>late</b>"

    expect(subject.normalize_title(value, [value], " | ")).to eq("Site | Site")
  end

  context "when site_title is specified" do
    it "returns site when title is blank" do
      expect(subject.normalize_title("site", nil, "-")).to eq("site")
      expect(subject.normalize_title("site", "", "-")).to eq("site")
    end

    it "joins title and site_title with separator" do
      expect(subject.normalize_title("site", "title", "-")).to eq("site-title")
    end

    it "joins title parts and site_title with separator" do
      expect(subject.normalize_title("site", %w[title subtitle], "-")).to eq("site-title-subtitle")
    end

    it "reverses title parts when reverse is true" do
      expect(subject.normalize_title("site", %w[title subtitle], "-", reverse: true)).to eq("subtitle-title-site")
    end

    it "does not add title when site title is longer than limit" do
      l = MetaTags.config.title_limit
      site_title = "a" * (l + 1)
      expect(subject.normalize_title(site_title, "title", "---")).to eq(site_title[0, l])
      expect(subject.normalize_title(site_title[0, l - 0], "title", "---")).to eq(site_title[0, l - 0])
      expect(subject.normalize_title(site_title[0, l - 1], "title", "---")).to eq(site_title[0, l - 1])
      expect(subject.normalize_title(site_title[0, l - 2], "title", "---")).to eq(site_title[0, l - 2])
      expect(subject.normalize_title(site_title[0, l - 3], "title", "---")).to eq(site_title[0, l - 3])
      expect(subject.normalize_title(site_title[0, l - 4], "title", "---")).to eq("#{site_title[0, l - 4]}---t")
    end

    it "truncates title when limit is reached" do
      site_title = "a" * 20
      title = "b" * (MetaTags.config.title_limit + 10)
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{site_title}-#{"b" * (MetaTags.config.title_limit - 21)}")
    end

    it "does not truncate title when title_limit is 0 or nil" do
      site_title = "a" * 20
      title = "b" * (MetaTags.config.title_limit + 10)

      MetaTags.config.title_limit = 0
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{site_title}-#{title}")

      MetaTags.config.title_limit = nil
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{site_title}-#{title}")
    end

    it "truncates title when limit is reached on unescaped value" do
      site_title = "a" * 20
      title = '"' * (MetaTags.config.title_limit + 10)
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{site_title}-#{"&quot;" * (MetaTags.config.title_limit - 21)}")
    end
  end

  context "when truncate_site_title_first is true" do
    before do
      MetaTags.config.truncate_site_title_first = true
    end

    it "does not add site title when title is longer than limit" do
      l = MetaTags.config.title_limit
      title = "a" * (l + 1)
      expect(subject.normalize_title("site", title, "---")).to eq(title[0, l])
      expect(subject.normalize_title("site", title[0, l - 0], "---")).to eq(title[0, l - 0])
      expect(subject.normalize_title("site", title[0, l - 1], "---")).to eq(title[0, l - 1])
      expect(subject.normalize_title("site", title[0, l - 2], "---")).to eq(title[0, l - 2])
      expect(subject.normalize_title("site", title[0, l - 3], "---")).to eq(title[0, l - 3])
      expect(subject.normalize_title("site", title[0, l - 4], "---")).to eq("s---#{title[0, l - 4]}")
    end

    it "truncates site title when limit is reached" do
      site_title = "a" * (MetaTags.config.title_limit + 10)
      title = "b" * 20
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{"a" * (MetaTags.config.title_limit - 21)}-#{title}")
    end

    it "does not truncate site title when title_limit is 0 or nil" do
      site_title = "a" * (MetaTags.config.title_limit + 10)
      title = "b" * 20

      MetaTags.config.title_limit = 0
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{site_title}-#{title}")

      MetaTags.config.title_limit = nil
      expect(subject.normalize_title(site_title, title, "-")).to eq("#{site_title}-#{title}")
    end
  end

  context "with text in Japanese" do
    let(:title) do
      "Microsoft Copilotは、あなたの言葉をパワフルなコンテンツに変える AI アシスタントです。あなたのニーズに合わせて、文章を生成、要約、編集、変換したり、コードや詩などの創造的なコンテンツを作成したりします。"
    end

    before do
      MetaTags.config.title_limit = 50
    end

    context "when natural separator has default value" do
      it "truncates description on space character" do
        expect(subject.normalize_title(nil, title, "-"))
          .to eq("Microsoft Copilotは、あなたの言葉をパワフルなコンテンツに変える AI")
      end
    end

    context "when natural separator is set to nil" do
      before do
        MetaTags.config.truncate_on_natural_separator = nil
      end

      it "truncates description on unicode codepoint" do
        expect(subject.normalize_title(nil, title, "-")).to eq(title[0, 50])
      end
    end
  end

  context "when truncate_array_items_at_boundaries is true" do
    before do
      MetaTags.config.title_limit = 5
      MetaTags.config.truncate_array_items_at_boundaries = true
    end

    it "keeps only whole parts for multi-part titles" do
      expect(subject.normalize_title("", %w[a a aaaa aa], "-")).to eq("a-a")
    end

    it "still truncates single-part titles" do
      expect(subject.normalize_title("", ["aaaaaa"], "-")).to eq("aaaaa")
    end
  end
end
