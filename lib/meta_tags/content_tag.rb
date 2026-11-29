# frozen_string_literal: true

module MetaTags
  # Represents an HTML meta tag with content (<tag></tag>).
  # Content should be passed as a `:content` attribute.
  class ContentTag < Tag
    # Renders the tag in a Rails view.
    #
    # @param view [ActionView::Base] instance of a Rails view.
    # @return [String] HTML string for the tag.
    def render(view)
      view.content_tag(name, attributes[:content], drop_blank_attribute_names(serialize_iso8601_attributes(attributes.except(:content))))
    end
  end
end
