# frozen_string_literal: true

module Comments
  class EditFormComponent < ApplicationComponent
    def initialize(comment:)
      @comment = comment
    end

    attr_reader :comment

    def post
      comment.post
    end
  end
end
