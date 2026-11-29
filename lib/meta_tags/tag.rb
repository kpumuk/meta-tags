# frozen_string_literal: true

module MetaTags
  # Represents an HTML meta tag with no content (<tag />).
  class Tag
    attr_reader :name, :attributes

    # Initializes a new instance of Tag class.
    #
    # @param name [String, Symbol] HTML tag name.
    # @param attributes [Hash] list of HTML tag attributes.
    def initialize(name, attributes = {})
      @name = name.to_s
      @attributes = attributes
    end

    # Renders the tag in a Rails view.
    #
    # @param view [ActionView::Base] instance of a Rails view.
    # @return [String] HTML string for the tag.
    def render(view)
      view.tag(name, drop_blank_attribute_names(serialize_iso8601_attributes(attributes)), MetaTags.config.open_meta_tags?)
    end

    protected

    # Removes attributes whose names are blank once converted to a String,
    # including names nested under +data+ and +aria+. Rails 6.1 through 7.2,
    # 8.0 before 8.0.5.2, and 8.1 before 8.1.4.1 render such a name as a
    # nameless attribute, which lets its value be parsed as further
    # attributes (CVE-2026-33168, GHSA-68p9-83h6-5wpj). Patched Rails drops
    # these names too.
    #
    # @param attributes [Hash] HTML tag attributes.
    # @return [Hash] HTML tag attributes without blank names.
    def drop_blank_attribute_names(attributes)
      # @type var result: Hash[String | Symbol, untyped]
      result = {}
      attributes.each do |key, value|
        name = key.to_s
        next if name.blank?

        if value.is_a?(Hash) && (name == "data" || name == "aria")
          value = value.reject { |nested_key, _| nested_key.to_s.blank? }
        end
        result[key] = value
      end
      result
    end

    # Serializes attribute values that support ISO 8601 formatting.
    #
    # @param attributes [Hash] HTML tag attributes.
    # @return [Hash] normalized HTML tag attributes.
    def serialize_iso8601_attributes(attributes)
      attributes.each do |key, value|
        attributes[key] = value.iso8601 if value.respond_to?(:iso8601)
      end
    end
  end
end
