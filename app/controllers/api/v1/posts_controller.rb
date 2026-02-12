# frozen_string_literal: true

module Api
  module V1
    class PostsController < BaseController
      before_action :set_post, only: %i[show update destroy]

      def index
        @posts = Post.includes(:comments).order(created_at: :desc)
        render json: { posts: @posts.as_json(only: %i[id title body created_at updated_at]) }
      end

      def show
        render json: { post: post_json(@post) }
      end

      def create
        @post = Post.new(post_params)
        if @post.save
          render json: { post: post_json(@post) }, status: :created, location: api_v1_post_url(@post)
        else
          render json: { errors: @post.errors.full_messages }, status: :unprocessable_content
        end
      end

      def update
        if @post.update(post_params)
          render json: { post: post_json(@post) }
        else
          render json: { errors: @post.errors.full_messages }, status: :unprocessable_content
        end
      end

      def destroy
        @post.destroy!
        head :no_content
      end

      private

      def set_post
        @post = Post.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { errors: ["Post not found"] }, status: :not_found
      end

      def post_params
        params.require(:post).permit(:title, :body)
      end

      def post_json(post)
        post.as_json(only: %i[id title body created_at updated_at])
      end
    end
  end
end
