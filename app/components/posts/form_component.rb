# frozen_string_literal: true

module Posts
  class FormComponent < ApplicationComponent
    def initialize(post:, inline: false)
      @post = post
      @inline = inline
    end

    attr_reader :post, :inline

    def form_url
      post.persisted? ? post_path(post) : posts_path
    end

    def submit_label
      post.persisted? ? "Update post" : "Create post"
    end

    def heading
      post.persisted? ? "Edit post" : "New post"
    end
  end
end
