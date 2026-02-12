# frozen_string_literal: true

module Comments
  class FormFrameComponent < ApplicationComponent
    def initialize(post:, comment: nil)
      @post = post
      @comment = comment || post.comments.build
    end

    attr_reader :post, :comment
  end
end
