# frozen_string_literal: true

module Api
  module V1
    class CommentsController < BaseController
      before_action :set_post
      before_action :set_comment, only: %i[show update destroy]

      def index
        @comments = @post.comments.order(created_at: :desc)
        render json: { comments: @comments.as_json(only: %i[id body post_id created_at updated_at]) }
      end

      def show
        render json: { comment: comment_json(@comment) }
      end

      def create
        @comment = @post.comments.build(comment_params)
        if @comment.save
          render json: { comment: comment_json(@comment) }, status: :created, location: api_v1_post_comment_url(@post, @comment)
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_content
        end
      end

      def update
        if @comment.update(comment_params)
          render json: { comment: comment_json(@comment) }
        else
          render json: { errors: @comment.errors.full_messages }, status: :unprocessable_content
        end
      end

      def destroy
        @comment.destroy!
        head :no_content
      end

      private

      def set_post
        @post = Post.find(params[:post_id])
      rescue ActiveRecord::RecordNotFound
        render json: { errors: ["Post not found"] }, status: :not_found
      end

      def set_comment
        @comment = @post.comments.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { errors: ["Comment not found"] }, status: :not_found
      end

      def comment_params
        params.require(:comment).permit(:body)
      end

      def comment_json(comment)
        comment.as_json(only: %i[id body post_id created_at updated_at])
      end
    end
  end
end
