# frozen_string_literal: true

module Posts
  class ListFrameComponent < ApplicationComponent
    def initialize(posts:)
      @posts = posts
    end

    attr_reader :posts
  end
end
