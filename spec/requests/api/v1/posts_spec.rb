# frozen_string_literal: true

require "rails_helper"

RSpec.describe "API V1 Posts", type: :request do
  let(:json_headers) { { "Accept" => "application/json", "Content-Type" => "application/json" } }

  describe "GET /api/v1/posts" do
    it "returns success and an array of posts" do
      post1 = Post.create!(title: "First", body: "Body one")
      post2 = Post.create!(title: "Second", body: "Body two")

      get api_v1_posts_path, headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["posts"]).to be_an(Array)
      expect(json["posts"].size).to eq(2)
      expect(json["posts"].first).to include("id" => post2.id, "title" => "Second", "body" => "Body two")
      expect(json["posts"].second).to include("id" => post1.id, "title" => "First", "body" => "Body one")
    end

    it "returns empty array when no posts" do
      get api_v1_posts_path, headers: json_headers

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body["posts"]).to eq([])
    end
  end

  describe "GET /api/v1/posts/:id" do
    it "returns the post when found" do
      post = Post.create!(title: "A post", body: "Some body.")

      get api_v1_post_path(post), headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["post"]).to include("id" => post.id, "title" => "A post", "body" => "Some body.")
      expect(json["post"]).to have_key("created_at")
      expect(json["post"]).to have_key("updated_at")
    end

    it "returns 404 when post not found" do
      get api_v1_post_path(id: 99999), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end
  end

  describe "POST /api/v1/posts" do
    it "creates a post and returns 201 with Location header" do
      post api_v1_posts_path, params: { post: { title: "New post", body: "New body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:created)
      expect(response.headers["Location"]).to eq(api_v1_post_url(Post.last))
      json = response.parsed_body
      expect(json["post"]["title"]).to eq("New post")
      expect(json["post"]["body"]).to eq("New body.")
      expect(json["post"]).to have_key("id")
      expect(Post.count).to eq(1)
    end

    it "returns 422 with errors when title is blank" do
      post api_v1_posts_path, params: { post: { title: "", body: "Body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Title can't be blank")
    end

    it "returns 422 with errors when body is blank" do
      post api_v1_posts_path, params: { post: { title: "Title", body: "" } }.to_json, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Body can't be blank")
    end
  end

  describe "PATCH /api/v1/posts/:id" do
    it "updates the post and returns 200" do
      post = Post.create!(title: "Original", body: "Original body.")

      patch api_v1_post_path(post), params: { post: { title: "Updated", body: "Updated body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:ok)
      json = response.parsed_body
      expect(json["post"]["title"]).to eq("Updated")
      expect(json["post"]["body"]).to eq("Updated body.")
      post.reload
      expect(post.title).to eq("Updated")
      expect(post.body).to eq("Updated body.")
    end

    it "returns 404 when post not found" do
      patch api_v1_post_path(id: 99999), params: { post: { title: "Title", body: "Body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end

    it "returns 422 with errors when title is blank" do
      post = Post.create!(title: "Title", body: "Body.")

      patch api_v1_post_path(post), params: { post: { title: "", body: "Body." } }.to_json, headers: json_headers

      expect(response).to have_http_status(:unprocessable_content)
      expect(response.parsed_body["errors"]).to include("Title can't be blank")
    end
  end

  describe "DELETE /api/v1/posts/:id" do
    it "destroys the post and returns 204" do
      post = Post.create!(title: "To delete", body: "Body.")

      delete api_v1_post_path(post), headers: json_headers

      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_blank
      expect(Post.exists?(post.id)).to be false
    end

    it "returns 404 when post not found" do
      delete api_v1_post_path(id: 99999), headers: json_headers

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["errors"]).to include("Post not found")
    end
  end
end
