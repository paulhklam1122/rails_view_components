# frozen_string_literal: true

module Posts
  class InlineFormFrameComponent < ApplicationComponent
    def initialize(new_post:, form_visible: false)
      @new_post = new_post
      @form_visible = form_visible
    end

    attr_reader :new_post, :form_visible

    def form_container_class
      ["inline-form-container", ("hidden" unless form_visible)].compact.join(" ")
    end
  end
end
