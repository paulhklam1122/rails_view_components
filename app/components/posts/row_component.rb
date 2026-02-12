# frozen_string_literal: true

module Posts
  class RowComponent < ApplicationComponent
    def initialize(post:, form_visible: false)
      @post = post
      @form_visible = form_visible
    end

    attr_reader :post, :form_visible

    def card_class
      form_visible ? "hidden" : ""
    end

    def form_class
      ["inline-form-container", (form_visible ? "" : "hidden")].compact.join(" ")
    end
  end
end
