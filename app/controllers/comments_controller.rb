# frozen_string_literal: true

class CommentsController < ApplicationController
  include ActionView::RecordIdentifier

  before_action :set_comment, only: %i[update]

  def create
    @post = Post.find(params[:post_id])
    @comment = @post.comments.build(comment_params)
    if @comment.save
      respond_to do |format|
        format.turbo_stream do
          comment_html = render_to_string(::Comments::CommentComponent.new(comment: @comment))
          form_frame_html = render_to_string(::Comments::FormFrameComponent.new(post: @post))
          render turbo_stream: [
            turbo_stream.prepend("post_#{@post.id}_comment_list", comment_html),
            turbo_stream.replace("post_#{@post.id}_comment_form", form_frame_html)
          ]
        end
        format.html { redirect_to posts_path, notice: "Comment was successfully added." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          form_frame_html = render_to_string(::Comments::FormFrameComponent.new(post: @post, comment: @comment))
          render turbo_stream: turbo_stream.replace("post_#{@post.id}_comment_form", form_frame_html), status: :unprocessable_content
        end
        format.html { redirect_to posts_path, alert: "Comment could not be saved." }
      end
    end
  end

  def update
    if @comment.update(comment_params)
      respond_to do |format|
        format.turbo_stream do
          comment_html = render_to_string(::Comments::CommentComponent.new(comment: @comment, form_visible: false))
          render turbo_stream: turbo_stream.replace(dom_id(@comment), comment_html)
        end
        format.html { redirect_to posts_path, notice: "Comment was successfully updated." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          comment_html = render_to_string(::Comments::CommentComponent.new(comment: @comment, form_visible: true))
          render turbo_stream: turbo_stream.replace(dom_id(@comment), comment_html), status: :unprocessable_content
        end
        format.html { redirect_to posts_path, alert: "Comment could not be updated." }
      end
    end
  end

  private

  def set_comment
    @comment = Comment.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:body)
  end
end
