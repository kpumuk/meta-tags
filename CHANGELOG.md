# Changelog

## Unreleased

Bugfixes:

- Omitted blank directive keys from structured `robots`, `googlebot`, and `bingbot` hashes instead of rendering empty entries, stray commas, or nameless `:value` directives alongside other directives or when a blank key has a value.
- Omitted `nil` elements of Array values for custom meta tags, so `display_meta_tags(testing: [nil, "kept"])` no longer renders an extra `<meta name="testing">` without `content`. Strings, `false`, and empty strings in the array render as before ([478](https://github.com/kpumuk/meta-tags/pull/478)).

## 2.25.0 (November 29, 2026) [☰](https://github.com/kpumuk/meta-tags/compare/v2.24.0...v2.25.0)

Bugfixes:

- Allowed `Time`, `Date`, `DateTime`, and `ActiveSupport::TimeWithZone` values in `title_tag_attributes` in RBS, including nested `data` attributes, to match the existing runtime rendering ([456](https://github.com/kpumuk/meta-tags/pull/456)).
- Made `skip_canonical_links_on_noindex` treat a standalone robots `none` directive as equivalent to `noindex, nofollow`, while leaving valued directives such as `max-image-preview:none` unaffected ([426](https://github.com/kpumuk/meta-tags/pull/426)).
- Made the `lowercase` title option transform decoded text instead of raw HTML, so numeric character references are lowercased and case-sensitive named entities retain their intended symbols ([427](https://github.com/kpumuk/meta-tags/pull/427)).
- Normalized site-only title fallbacks for mirrored titles and the `title` helper, applying text cleanup and title length limits while preserving site casing ([450](https://github.com/kpumuk/meta-tags/pull/450)).
- Allowed an explicit `nil` title in the `title` helper RBS signature, matching the existing runtime behavior ([428](https://github.com/kpumuk/meta-tags/pull/428)).
- Allowed `nil` for `keywords_limit` in RBS to match the existing unlimited-keywords runtime behavior ([451](https://github.com/kpumuk/meta-tags/pull/451)).
- Applied controller `@page_title`, `@page_description`, and `@page_keywords` metadata during `render_to_string`, matching ordinary template rendering ([454](https://github.com/kpumuk/meta-tags/pull/454)).
- Compared crawler names case-insensitively in robots handling. Robots helpers now apply `follow` over `nofollow` and `noindex` over `index` when targets differ only in case, using the first spelling supplied, and `skip_canonical_links_on_noindex` recognizes mixed-case custom `robots`, `googlebot`, and `bingbot` tags such as `"Robots" => "noindex"` ([457](https://github.com/kpumuk/meta-tags/pull/457)).
- Made the privileged Dependabot lockfile workflow match artifact names literally against the pull request's existing lockfiles, so names starting with a dash can no longer bypass the allowlist ([458](https://github.com/kpumuk/meta-tags/pull/458)).
- Renewed the gem signing certificate, which expired on September 29, 2026, so releases can be signed again and installed with a RubyGems trust policy such as `gem install meta-tags -P MediumSecurity`. A weekly check now fails 30 days before the certificate expires ([464](https://github.com/kpumuk/meta-tags/pull/464)).
- Dropped the contents of `<script>` and `<style>` elements when stripping HTML from titles, descriptions, and keywords, matching Rails' `strip_tags`. Inline scripts, JSON blobs, and CSS no longer appear in `<meta name="description">` or mirrored tags such as `og:description`. As in browsers, an unclosed `<script>` or `<style>` hides the rest of the value ([465](https://github.com/kpumuk/meta-tags/pull/465)).
- Dropped attribute names that are blank once converted to a string, such as `""`, `" "`, or `:" "`, from `icon`, `alternate`, and `title_tag_attributes` hashes and the `data` and `aria` hashes nested in them. Rails 6.1 through 7.2, 8.0 before 8.0.5.2, and 8.1 before 8.1.4.1 render such a name as a nameless attribute, so its value could be parsed as further attributes, such as an event handler (CVE-2026-33168, GHSA-68p9-83h6-5wpj). Output on patched Rails versions is unchanged ([470](https://github.com/kpumuk/meta-tags/pull/470)).

Changes:

- Ruby 3.2 is now the minimum supported version. Ruby 3.0 and 3.1 are no longer supported ([444](https://github.com/kpumuk/meta-tags/pull/444)).
- Rails 6.1 is now the minimum version the gem declares, matching the documented and tested support. Rails 6.0 was never tested; on Rails 6.0, Bundler keeps resolving `meta-tags` to 2.24.0, and requiring a newer version fails to resolve because it depends on `actionpack >= 6.1.0` ([469](https://github.com/kpumuk/meta-tags/pull/469)).
- Avoided HTML parsing for plain UTF-8 ASCII metadata text while preserving normalization and escaping behavior ([452](https://github.com/kpumuk/meta-tags/pull/452)).
- Avoided normalizing or validating discarded keyword suffixes in large arrays with a positive character limit, while keeping small arrays on the eager path ([453](https://github.com/kpumuk/meta-tags/pull/453)).
- Bounded the HTML parsing cost of long `title`, `description`, and `keywords` values when a positive character limit applies: only the part of each value before its 2,049th `<` is read at the default limits (four times the limit for limits above 512), so rendering a large HTML body as a description no longer slows down with the amount of markup in it. Text behind more markup than that is ignored, and every `<` counts, including those inside scripts. Long attribute values such as inline images are read whole. Unlimited configurations (`nil` or `0` limits) still read the whole value ([468](https://github.com/kpumuk/meta-tags/pull/468)).
- Hardened the release workflow: it installs dependencies before building the gem and installs them frozen to the committed lockfile, so publishing never uses a fresh dependency resolution ([422](https://github.com/kpumuk/meta-tags/pull/422), [471](https://github.com/kpumuk/meta-tags/pull/471)).

## 2.24.0 (September 1, 2026) [☰](https://github.com/kpumuk/meta-tags/compare/v2.23.0...v2.24.0)

Features:

- Added the `truncate_array_items_at_boundaries` option for `title` and `keywords` arrays. When enabled, multi-item arrays stop before an overflowing item instead of cutting that item in the middle. The first or only item can still be truncated, so a non-empty value does not become empty ([354](https://github.com/kpumuk/meta-tags/pull/354)).

  ```ruby
  MetaTags.configure do |config|
    config.title_limit = 12
    config.truncate_array_items_at_boundaries = true
  end

  display_meta_tags(title: ["Shoes", "Running", "Men"])
  # => <title>Shoes</title>
  # With the option disabled: <title>Shoes | Runn</title>
  ```

- Added hash-based custom directives for `robots`, `googlebot`, and `bingbot`. `nil` and `true` produce valueless directives, `false` omits a directive, and other values use `name:value`; existing robots helpers and legacy scalar and array values remain supported ([224](https://github.com/kpumuk/meta-tags/pull/224), rebased in [361](https://github.com/kpumuk/meta-tags/pull/361), corrected in [406](https://github.com/kpumuk/meta-tags/pull/406)).

  ```ruby
  display_meta_tags(
    robots: {
      "max-snippet" => -1,
      "max-video-preview" => -1
    }
  )
  # => <meta name="robots" content="max-snippet:-1, max-video-preview:-1">
  ```

Bugfixes:

- Made `skip_canonical_links_on_noindex` follow the directives that are actually rendered. Empty crawler lists and blank crawler names no longer suppress canonical links, while effective `noindex` directives in custom `robots`, `googlebot`, and `bingbot` values do ([405](https://github.com/kpumuk/meta-tags/pull/405), [413](https://github.com/kpumuk/meta-tags/pull/413), [416](https://github.com/kpumuk/meta-tags/pull/416)).
- Preserved legacy scalar and array custom robots values instead of treating every value as a directive hash. This also fixes valueless directives being serialized with a trailing colon and disabled directives being rendered as `name:false` ([406](https://github.com/kpumuk/meta-tags/pull/406)).
- Preserved an inherited `itemprop` on anonymous values inside recursively structured metadata, including arrays of Open Graph images. Named subproperties still do not inherit the attribute, and an explicit nested value still wins ([410](https://github.com/kpumuk/meta-tags/pull/410)).
- Suppressed icon and array-form alternate links when their URL is `nil` or blank, instead of rendering unusable `href=""` elements ([411](https://github.com/kpumuk/meta-tags/pull/411)).
- Fixed `MetaTagsCollection#page_title` when `site` is supplied through method defaults. It now excludes the site while `full_title` continues to include it ([412](https://github.com/kpumuk/meta-tags/pull/412)).

  ```ruby
  collection.page_title(site: "Site", title: "Page") # => "Page"
  collection.full_title(site: "Site", title: "Page") # => "Site | Page"
  ```

- Deep-merged the `og` and `open_graph` aliases when both appear in one input hash, instead of silently discarding the canonical `og` value. `og` wins conflicting leaves in the same input; separate updates retain their existing last-update precedence ([414](https://github.com/kpumuk/meta-tags/pull/414)).
- Aligned the packaged RBS contracts with existing runtime behavior: `description_limit` accepts `nil`, `title_tag_attributes` accepts Rails-style nested arrays and numeric or boolean values, and recursive metadata accepts finite `Float` values ([415](https://github.com/kpumuk/meta-tags/pull/415), [418](https://github.com/kpumuk/meta-tags/pull/418), [419](https://github.com/kpumuk/meta-tags/pull/419)).
- Fixed the `lowercase` title option so it is consumed even when the page title is absent, rather than leaking into `<meta name="lowercase">`. String-like title values implementing `#to_str` are now coerced before lowercasing instead of raising `NoMethodError` ([420](https://github.com/kpumuk/meta-tags/pull/420)).

Changes:

- **MetaTags 3.0 migration:** direct Symbols in nested custom-tag arrays now emit a deprecation warning. MetaTags 2.x still renders them literally by default; set `resolve_symbolic_references_in_arrays = true` to opt in to 3.0 reference semantics now, and use Strings for values that should remain literal. Direct hash references, explicit `{_: ...}` references, top-level arrays, and specialized arrays keep their existing behavior ([409](https://github.com/kpumuk/meta-tags/pull/409)).

  ```ruby
  MetaTags.configure do |config|
    config.resolve_symbolic_references_in_arrays = true
  end

  display_meta_tags(
    image_src: "https://example.com/image.png",
    og: {image: [:image_src]}
  )
  # => <link rel="image_src" href="https://example.com/image.png">
  #    <meta property="og:image" content="https://example.com/image.png">
  ```

- Made README rendering examples executable regression tests and repaired confirmed dead reference links, reducing the chance that documented output drifts from the renderer ([404](https://github.com/kpumuk/meta-tags/pull/404), [417](https://github.com/kpumuk/meta-tags/pull/417)).
- Made the `steep` Rake task propagate type-checking failures and reconciled the RBS signatures with the current Ruby implementation, so CI can no longer report success after Steep errors ([407](https://github.com/kpumuk/meta-tags/pull/407)).
- Refreshed the supported development lockfiles, split Ruby 3.1 compatibility locks where patched dependencies require newer Ruby, and added an advisory audit covering every committed supported lockfile ([408](https://github.com/kpumuk/meta-tags/pull/408)).
- Hardened GitHub Actions by removing untrusted checkouts from the privileged Dependabot workflow, declaring token permissions, adding stable required checks and a security policy, and enforcing OpenSSF Scorecards and pedantic zizmor checks ([357](https://github.com/kpumuk/meta-tags/pull/357), [358](https://github.com/kpumuk/meta-tags/pull/358), [359](https://github.com/kpumuk/meta-tags/pull/359), [360](https://github.com/kpumuk/meta-tags/pull/360), [362](https://github.com/kpumuk/meta-tags/pull/362), [374](https://github.com/kpumuk/meta-tags/pull/374)).
- Updated the GitHub Actions toolchain throughout the release cycle, including `actions/checkout`, artifact upload, GitHub App authentication, `ruby/setup-ruby`, RubyGems release automation, Scorecards, and zizmor ([367](https://github.com/kpumuk/meta-tags/pull/367), [376](https://github.com/kpumuk/meta-tags/pull/376), [397](https://github.com/kpumuk/meta-tags/pull/397), [399](https://github.com/kpumuk/meta-tags/pull/399), [401](https://github.com/kpumuk/meta-tags/pull/401), [402](https://github.com/kpumuk/meta-tags/pull/402), [403](https://github.com/kpumuk/meta-tags/pull/403)).

## 2.23.0 (March 16, 2026) [☰](https://github.com/kpumuk/meta-tags/compare/v2.22.3...v2.23.0)

Bugfixes:

- Fixed `title` helper to always return a string, joining array titles with the configured separator ([344](https://github.com/kpumuk/meta-tags/pull/344)).
- Fixed packaged RBS interfaces for Rails helpers so `_ActionViewBase` and `_ActionControllerBase` resolve for gem consumers ([345](https://github.com/kpumuk/meta-tags/pull/345)).

Changes:

- Refreshed README and generated docs to describe modern SEO guidance more accurately, while keeping legacy metadata features documented as compatibility options ([349](https://github.com/kpumuk/meta-tags/pull/349)).
- Optimized property tag matching to improve metadata rendering performance and reduce allocations and memory use on the hot render path ([350](https://github.com/kpumuk/meta-tags/pull/350)).

## 2.22.3 (January 7, 2026) [☰](https://github.com/kpumuk/meta-tags/compare/v2.22.2...v2.22.3)

Changes:

- Upper limit for Ruby on Rails version is no longer enforced (https://github.com/kpumuk/meta-tags/pull/340)
- Added Ruby 4.0 the build matrix (https://github.com/kpumuk/meta-tags/pull/341)

## 2.22.2 (October 25, 2025) [☰](https://github.com/kpumuk/meta-tags/compare/v2.22.1...v2.22.2)

Changes:

- Added Ruby on Rails 8.0 to the build matrix, removed Rails 6.0 ([321](https://github.com/kpumuk/meta-tags/pull/321))
- Added support for Ruby on Rails 8.1 ([337](https://github.com/kpumuk/meta-tags/pull/337))

## 2.22.1 (September 20, 2024) [☰](https://github.com/kpumuk/meta-tags/compare/v2.22.0...v2.22.1)

Changes:

- Removed `meta-tags.gemspec` and `Rakefile` from the gem package ([312](https://github.com/kpumuk/meta-tags/pull/312))
- Use GitHub actions to build, sign and publish the gem ([314](https://github.com/kpumuk/meta-tags/pull/314), [315](https://github.com/kpumuk/meta-tags/pull/315), [316](https://github.com/kpumuk/meta-tags/pull/316))

## 2.22.0 (July 15, 2024) [☰](https://github.com/kpumuk/meta-tags/compare/v2.21.0...v2.22.0)

Changes:

- Added support for Ruby on Rails 7.2 ([303](https://github.com/kpumuk/meta-tags/pull/303))

## 2.21.0 (April 11, 2024) [☰](https://github.com/kpumuk/meta-tags/compare/v2.20.0...v2.21.0)

Bugfixes:

- Removed a duplicated `title_tag_attributes` configuration from the initializer ([287](https://github.com/kpumuk/meta-tags/pull/287)).

Changes:

- Ruby older than 3.0 is no longer supported.
- Added `truncate_on_natural_separator` configuration option to the initializer ([287](https://github.com/kpumuk/meta-tags/pull/287)).

## 2.20.0 (December 26, 2023) [☰](https://github.com/kpumuk/meta-tags/compare/v2.19.0...v2.20.0)

Features:

- Introduced `truncate_on_natural_separator` configuration option to change or disable truncation on natural separator ([283](https://github.com/kpumuk/meta-tags/pull/283)).
- Introduced `title_tag_attributes` configuration option to add HTML attributes to the title tag ([284](https://github.com/kpumuk/meta-tags/pull/284)).

Changes:

- Switched builds from CircleCI to Github Actions ([273](https://github.com/kpumuk/meta-tags/pull/273))
- Ruby on Rails < 6.0 is no longer supported.

## 2.19.0 (October 5, 2023) [☰](https://github.com/kpumuk/meta-tags/compare/v2.18.0...v2.19.0)

Changes:

- Switched code style from custom rules to Standard ([246](https://github.com/kpumuk/meta-tags/pull/246)).
- Switched from testing Rails using environment variables to Appraisal gem ([251](https://github.com/kpumuk/meta-tags/pull/251)).
- Ruby 2.7 is minimum supported version ([257](https://github.com/kpumuk/meta-tags/pull/257))
- Added support for Rails 7.1 ([267](https://github.com/kpumuk/meta-tags/pull/267))

## 2.18.0 (September 15, 2022) [☰](https://github.com/kpumuk/meta-tags/compare/v2.17.0...v2.18.0)

Changes:

- Fallback to site name when title is empty in mirrored tags ([243](https://github.com/kpumuk/meta-tags/pull/243))

## 2.17.0 (July 5, 2022) [☰](https://github.com/kpumuk/meta-tags/compare/v2.16.0...v2.17.0)

Changes:

- Separate RBS files to \_internal directory to avoid exposing RBS ([237](https://github.com/kpumuk/meta-tags/pull/237))
- Added Ruby 3.1 to supported versions, Ruby 2.6 is minimum supported version ([235](https://github.com/kpumuk/meta-tags/pull/235/))

## 2.16.0 (September 24, 2021) [☰](https://github.com/kpumuk/meta-tags/compare/v2.15.0...v2.16.0)

Changes:

- Updated maximum dependency specified in gemspec (Getting Ready for Rails 7)
- Added RBS type definitions.

## 2.15.0 (August 2, 2021) [☰](https://github.com/kpumuk/meta-tags/compare/v2.14.0...v2.15.0)

Changes:

- Added Ruby 3.0 to supported versions
- Ruby 2.5 is now a required minimum version (we dropped official support for Ruby versions older than 2.5 about 8 months ago)
- Added `skip_canonical_links_on_noindex` configuration variable that allows to disable canonical links of the pages that are excluded from indexing ([214](https://github.com/kpumuk/meta-tags/pull/214))
- Added support for `itemprop` in `_` tag for custom tags ([203](https://github.com/kpumuk/meta-tags/pull/203))

Bugfixes:

- Fixed error "can't modify frozen String" in `strip_tags`.
- Fixed Ruby warning about an instance variable that is not initialized.

## 2.14.0 (December 10, 2020) [☰](https://github.com/kpumuk/meta-tags/compare/v2.13.0...v2.14.0)

Changes:

- Dropped official support for Rails older than 5.1 and Ruby older than 2.5 (both reached their End of Life)
- Added support for Rails 6.1

Bugfixes:

- Fixed Rails 6 deprecation warning.

## 2.13.0 (October 10, 2019) [☰](https://github.com/kpumuk/meta-tags/compare/v2.12.0...v2.13.0)

Bugfixes:

- Fixed Rails 6 deprecation warning.

## 2.12.0 (September 10, 2019) [☰](https://github.com/kpumuk/meta-tags/compare/v2.11.1...v2.12.0)

Features:

- Indexing directives (`noindex`, `nofollow`, etc. now support an array of robot names as a value).
- Added support for `link[rel='manifest']` ([199](https://github.com/kpumuk/meta-tags/pull/199))

Bugfixes:

- When `noindex` uses "robots" as a value, `nofollow` ignores a custom robot name, and switches to "robots" as well

## 2.11.1 (January 19, 2019) [☰](https://github.com/kpumuk/meta-tags/compare/v2.11.0...v2.11.1)

Features:

- Rails 6 is officially supported.

## 2.11.0 (November 16, 2018) [☰](https://github.com/kpumuk/meta-tags/compare/v2.10.0...v2.11.0)

Features:

- Added a configuration option `minify_output` to remove new line characters between meta tags ([182](https://github.com/kpumuk/meta-tags/pull/182))
- Title, description, and keywords can be an object responding to `#to_str` ([183](https://github.com/kpumuk/meta-tags/pull/183))

Bugfixes:

- Truncate title before escaping HTML characters ([180](https://github.com/kpumuk/meta-tags/pull/180))

## 2.10.0 (June 8, 2018) [☰](https://github.com/kpumuk/meta-tags/compare/v2.9.0...v2.10.0)

Features:

- Allow `MetaTagsCollection#update` to receive an object ([169](https://github.com/kpumuk/meta-tags/pull/169))

## 2.9.0 (March 29, 2018) [☰](https://github.com/kpumuk/meta-tags/compare/v2.8.0...v2.9.0)

Features:

- Added ability to add `index` robots meta tag (thanks to @rafallo)

## 2.8.0 (February 28, 2018) [☰](https://github.com/kpumuk/meta-tags/compare/v2.7.1...v2.8.0)

Features:

- Added noarchive support.

Changes:

- Updated default description size to 300 as a new recommended truncation limit.

## 2.7.1 (February 1, 2018) [☰](https://github.com/kpumuk/meta-tags/compare/v2.7.0...v2.7.1)

Changes:

- Properly generate Open Graph meta tags for object types that fail to provide a proper scope (e.g. `restaurant:contact_info` metadata for `restaurant:restaurant` object type).

Bugfixes:

- Description truncated to empty string and removed from meta tags when limit is set to `0` (while documentation suggests we should remove limits in this case).

## 2.7.0 (November 22, 2017) [☰](https://github.com/kpumuk/meta-tags/compare/v2.6.0...v2.7.0)

Changes:

- Generate open meta tags (`<meta ... >`) instead of closed meta tags (`<meta ... />`) by default, which is . Added a new option to switch back to self-closing meta tags, which are valid in HTML5, but unnecessary.

## 2.6.0 (August 24, 2017) [☰](https://github.com/kpumuk/meta-tags/compare/v2.5.0...v2.6.0)

Features:

- Optionally avoid downcasing keywords
- Added Rails generator to create an initializer with the default settings.
- Added a configuration option `truncate_site_title_first` which enables site title truncation when title limit is reached.
- When `Time`, `Date`, or `DateTime` passed as a meta tag value, it will be formatted according to ISO 8601.

Bugfixes:

- When title limit reached with `reverse` set to `true`, properly truncate the last item of the title array instead of the first one.
- Do not merge title and site title for OpenGraph, site title is available for reference as `:site`, and full title as `:full_title`.

Changes:

- Removed Google "author" and "publisher" links, as Google deprecated these options (https://support.google.com/webmasters/answer/6083347?hl=en)

## 2.5.0 (August 23, 2017) [☰](https://github.com/kpumuk/meta-tags/compare/v2.4.1...v2.5.0)

Features:

- Fully support [Open Graph objects](https://developers.facebook.com/docs/reference/opengraph) meta tags.

Changes:

- Dropped official support for Rails older than 4.2 and Ruby older than 2.2 (both reached their End of Life)

## 2.4.1 (May 15, 2017) [☰](https://github.com/kpumuk/meta-tags/compare/v2.4.0...v2.4.1)

Features:

- Rails 5.1 support added

## 2.4.0 (December 8, 2016) [☰](https://github.com/kpumuk/meta-tags/compare/v2.3.1...v2.4.0)

Features:

- Added amphtml links support

Bugfixes:

- Fixed `place` attribute meta tag generation

## 2.3.1 (September 13, 2016) [☰](https://github.com/kpumuk/meta-tags/compare/v2.2.0...v2.3.1)

Changes:

- Added follow meta tag support

Features:

- Added support for article meta tags

## 2.2.0 (August 24, 2016) [☰](https://github.com/kpumuk/meta-tags/compare/v2.1.0...v2.2.0)

Changes:

- Ruby on Rails < 3.2 is no longer supported

Features:

- Added support for `<link rel="image_src" href="...">` tag
- Added support for App Links
- Added support for `follow` meta tag

Bugfixes:

- Fixed double escaping for ampersands (thanks to @srecnig)
- Removed usage of `alias_method_chain` to fix deprecation warnings with Rails 5
- Fixed the issue when title was truncated in some cases, when site_title was blank
- Fixed meta tag attributes for `fb:` meta tags

## 2.1.0 (October 6, 2015) [☰](https://github.com/kpumuk/meta-tags/compare/v2.0.0...v2.1.0)

Changes:

- Ruby < 2.0 is no longer supported

Features:

- Added charset meta tag
- Added ability to configure limits for title, description, keywords
- Added OpenSearch links support
- Added icon links support
- Alternate links can now be generated for RSS or mobile versions

Bugfixes

- Generate `<meta name=""/>` instead of `<meta property=""/>` for custom meta tags
- Double HTML escaping in meta tags

## 2.0.0 (April 15, 2014) [☰](https://github.com/kpumuk/meta-tags/compare/v1.6.0...v2.0.0)

Features:

- Fully refactored code base.

Bugfixes:

- Symlink references in nested hashes include use normalized meta tag values.

## 1.6.0 (April 14, 2014) [☰](https://github.com/kpumuk/meta-tags/compare/v1.5.0...v1.6.0)

Features:

- Added "alternate" links support
- Added Google "author" and "publisher" links
- Implemented mirrored values inside namespaces declared as hashes

Breaking changes:

- Removed support of Rails older than 3.0.0 due to the bug in `Hash#deep_merge` (does not support `HashWithIndifferentAccess`)

## 1.5.0 (May 7, 2013) [☰](https://github.com/kpumuk/meta-tags/compare/v1.4.1...v1.5.0)

Features:

- Added "prev" and "next" links support
- Added refresh meta tag support

## 1.4.1 (March 14, 2013) [☰](https://github.com/kpumuk/meta-tags/compare/v1.4.0...v1.4.1)

Bugfixes:

- Added support for Hash inside of an Array

## 1.4.0 (March 14, 2013) [☰](https://github.com/kpumuk/meta-tags/compare/v1.3.0...v1.4.0)

Features:

- Added support of custom meta tags

## 1.3.0 (February 13, 2013) [☰](https://github.com/kpumuk/meta-tags/compare/v1.2.6...v1.3.0)

Features:

- Added Hash and Array as possible contents for the meta tags. Check README for details
- Added support of string meta tag names
- Allow to disable noindex and nofollow using `false` as a value

Bugfixes:

- Do not display title HTML tag when title is blank
- Do not display OpenGraph tags when content is empty

## 1.2.6 (March 4, 2012) [☰](https://github.com/kpumuk/meta-tags/compare/v1.2.5...v1.2.6)

Features:

- jQuery.pjax support via `display_title` method. Check README for details

## 1.2.5 (March 3, 2012) [☰](https://github.com/kpumuk/meta-tags/compare/v1.2.4...v1.2.5)

Bugfixes:

- Fixed bug with overriding open graph attributes
- Fixed incorrect page title when `:site` is is blank
- Normalize `:og` attribute to `:open_graph`

## 1.2.4 (April 26, 2011) [☰](https://github.com/kpumuk/meta-tags/compare/v1.2.3...v1.2.4)

Features:

- Added support for Open Graph meta tags

Bugfixes:

- Fixed bug with double HTML escaping in title separator
- Allow to set meta title without a separator

## 1.2.2, 1.2.3 (June 10, 2010) [☰](https://github.com/kpumuk/meta-tags/compare/v1.2.1...v1.2.3)

Bugfixes:

- Fixed action_pack integration (welcome back `alias_method_chain`)
- Fixed bug when `@page_*` variables did not work

## 1.2.1 (June 2, 2010) [☰](https://github.com/kpumuk/meta-tags/compare/v1.2.0...v1.2.1)

Bugfixes:

- Fixed deprecation warning about `html_safe!`

## 1.2.0 (May 31, 2010) [☰](https://github.com/kpumuk/meta-tags/compare/v1.1.1...v1.2.0)

Bugfixes:

- Fixed bug when title is set through Array, and `:lowercase` is true
- Updated `display_meta_tags` to be compatible with rails_xss

## 1.1.1 (November 21, 2009) [☰](https://github.com/kpumuk/meta-tags/compare/v1.1.0...v1.1.1)

Features:

- Added support for canonical link element
- Added YARD documentation

## 1.1.0 (November 5, 2009) [☰](https://github.com/kpumuk/meta-tags/commits/v1.1.0)

Features:

- Added ability to specify title as an Array of parts
- Added helper for `noindex`
- Added `nofollow` meta tag support

Bugfixes:

- Fixed Rails 2.3 deprecation warnings
