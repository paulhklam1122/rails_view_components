# frozen_string_literal: true

module Posts
  class CardComponent < ApplicationComponent
    def initialize(post:)
      @post = post
    end

    attr_reader :post
  end
end
