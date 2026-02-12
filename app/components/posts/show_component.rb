# frozen_string_literal: true

module Posts
  class ShowComponent < ApplicationComponent
    def initialize(post:, form_visible: false)
      @post = post
      @form_visible = form_visible
    end

    attr_reader :post, :form_visible

    def form_container_class
      ["inline-form-container", ("hidden" unless form_visible)].compact.join(" ")
    end
  end
end
