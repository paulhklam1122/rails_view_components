# frozen_string_literal: true

require "rails_helper"

RSpec.describe Post, type: :model do
  describe "associations" do
    it "has many comments" do
      association = described_class.reflect_on_association(:comments)
      expect(association.macro).to eq(:has_many)
      expect(association.options[:dependent]).to eq(:destroy)
    end
  end

  describe "validations" do
    it "is valid with a title and body" do
      post = described_class.new(title: "A title", body: "Some body text.")
      expect(post).to be_valid
    end

    it "is invalid without a title" do
      post = described_class.new(title: "", body: "Some body.")
      expect(post).not_to be_valid
      expect(post.errors[:title]).to include("can't be blank")
    end

    it "is invalid without a body" do
      post = described_class.new(title: "A title", body: "")
      expect(post).not_to be_valid
      expect(post.errors[:body]).to include("can't be blank")
    end
  end

  describe "dependent destroy" do
    it "destroys associated comments when the post is destroyed" do
      post = Post.create!(title: "Post", body: "Body")
      comment = post.comments.create!(body: "A comment")

      expect { post.destroy }.to change(Comment, :count).by(-1)
      expect(Comment.exists?(comment.id)).to be false
    end
  end
end
