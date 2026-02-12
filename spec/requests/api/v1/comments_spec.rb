# frozen_string_literal: true

require "rails_helper"

RSpec.describe "API V1 Comments", type: :request do
  let(:json_headers) { { "Accept" => "application/json", "Content-Type" => "application/json" } }
  let(:post_record) { Post.create!(title: "A post", body: "Post body.") }

  describe "GET /api/v1/posts/:post_id/comments" do
    it "returns success and an array of comments for the post" do
      c1 = post_record.comments.create!(body: "First comment")
      c2 = post_record.comments.create!(body: "Second comment")

      get api_v1_post_comments_path(post_record), headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["comments"]).to be_an(Array)
      expect(json["comments"].size).to eq(2)
      expect(json["comments"].first).to include("id" => c2.id, "body" => "Second comment", "post_id" => post_record.id)
      expect(json["comments"].second).to include("id" => c1.id, "body" => "First comment", "post_id" => post_record.id)
    end

    it "returns empty array when post has no comments" do
      get api_v1_post_comments_path(post_record), headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["comments"]).to eq([])
    end

    it "returns 404 when post not found" do
      get api_v1_post_comments_path(post_id: 99999), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end
  end

  describe "GET /api/v1/posts/:post_id/comments/:id" do
    it "returns the comment when found" do
      comment = post_record.comments.create!(body: "A comment.")

      get api_v1_post_comment_path(post_record, comment), headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["comment"]).to include("id" => comment.id, "body" => "A comment.", "post_id" => post_record.id)
      expect(json["comment"]).to have_key("created_at")
      expect(json["comment"]).to have_key("updated_at")
    end

    it "returns 404 when comment not found" do
      get api_v1_post_comment_path(post_record, id: 99999), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Comment not found")
    end

    it "returns 404 when post not found" do
      comment = post_record.comments.create!(body: "A comment.")

      get api_v1_post_comment_path(post_id: 99999, id: comment.id), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end
  end

  describe "POST /api/v1/posts/:post_id/comments" do
    it "creates a comment and returns 201 with Location header" do
      post api_v1_post_comments_path(post_record), params: { comment: { body: "New comment." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:created)
      expect(response.headers["Location"]).to eq(api_v1_post_comment_url(post_record, Comment.last))
      json = response.parsed_body
      expect(json["comment"]["body"]).to eq("New comment.")
      expect(json["comment"]["post_id"]).to eq(post_record.id)
      expect(json["comment"]).to have_key("id")
      expect(post_record.comments.count).to eq(1)
    end

    it "returns 422 with errors when body is blank" do
      post api_v1_post_comments_path(post_record), params: { comment: { body: "" } }.to_json, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Body can't be blank")
    end

    it "returns 404 when post not found" do
      post api_v1_post_comments_path(post_id: 99999), params: { comment: { body: "Body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end
  end

  describe "PATCH /api/v1/posts/:post_id/comments/:id" do
    it "updates the comment and returns 200" do
      comment = post_record.comments.create!(body: "Original body.")

      patch api_v1_post_comment_path(post_record, comment), params: { comment: { body: "Updated body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["comment"]["body"]).to eq("Updated body.")
      comment.reload
      expect(comment.body).to eq("Updated body.")
    end

    it "returns 404 when comment not found" do
      patch api_v1_post_comment_path(post_record, id: 99999), params: { comment: { body: "Body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Comment not found")
    end

    it "returns 422 with errors when body is blank" do
      comment = post_record.comments.create!(body: "Body.")

      patch api_v1_post_comment_path(post_record, comment), params: { comment: { body: "" } }.to_json, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Body can't be blank")
    end
  end

  describe "DELETE /api/v1/posts/:post_id/comments/:id" do
    it "destroys the comment and returns 204" do
      comment = post_record.comments.create!(body: "To delete.")

      delete api_v1_post_comment_path(post_record, comment), headers: json_headers

      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_blank
      expect(Comment.exists?(comment.id)).to be false
    end

    it "returns 404 when comment not found" do
      delete api_v1_post_comment_path(post_record, id: 99999), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Comment not found")
    end

    it "returns 404 when post not found" do
      comment = post_record.comments.create!(body: "Body.")

      delete api_v1_post_comment_path(post_id: 99999, id: comment.id), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end
  end
end
