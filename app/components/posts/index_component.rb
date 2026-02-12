# frozen_string_literal: true

module Posts
  class IndexComponent < ApplicationComponent
    def initialize(posts:, new_post: nil, form_visible: false)
      @posts = posts
      @new_post = new_post || Post.new
      @form_visible = form_visible
    end

    attr_reader :posts, :new_post, :form_visible
  end
end
