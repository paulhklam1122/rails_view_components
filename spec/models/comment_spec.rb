# frozen_string_literal: true

require "rails_helper"

RSpec.describe Comment, type: :model do
  describe "associations" do
    it "belongs to a post" do
      association = described_class.reflect_on_association(:post)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe "validations" do
    it "is valid with a body" do
      post = Post.create!(title: "Post", body: "Body")
      comment = described_class.new(body: "A comment.", post: post)
      expect(comment).to be_valid
    end

    it "is invalid without a body" do
      post = Post.create!(title: "Post", body: "Body")
      comment = described_class.new(body: "", post: post)
      expect(comment).not_to be_valid
      expect(comment.errors[:body]).to include("can't be blank")
    end
  end
end
