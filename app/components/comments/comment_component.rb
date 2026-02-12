# frozen_string_literal: true

module Comments
  class CommentComponent < ApplicationComponent
    def initialize(comment:, form_visible: false)
      @comment = comment
      @form_visible = form_visible
    end

    attr_reader :comment, :form_visible

    def form_container_class
      ["post-card-comment-edit-form-wrap", ("hidden" unless form_visible)].compact.join(" ")
    end

    def comment_display_class
      form_visible ? "hidden" : ""
    end
  end
end
