# frozen_string_literal: true

class PostsController < ApplicationController
  before_action :set_post, only: %i[show edit update destroy]

  def index
    @posts = Post.includes(:comments).order(created_at: :desc)
    @new_post = Post.new
    render Posts::IndexComponent.new(posts: @posts, new_post: @new_post)
  end

  def show
    render Posts::ShowComponent.new(post: @post, form_visible: false)
  end

  def new
    @post = Post.new
    render Posts::FormComponent.new(post: @post)
  end

  def create
    @post = Post.new(post_params)
    if @post.save
      respond_to do |format|
        format.turbo_stream do
          form_frame_html = render_to_string(::Posts::InlineFormFrameComponent.new(new_post: Post.new, form_visible: false))
          flash_html = '<p class="flash flash-notice">Post was successfully created.</p>'.html_safe
          row_html = render_to_string(::Posts::RowComponent.new(post: @post))
          new_item_html = "<li>#{row_html}</li>".html_safe

          streams = [
            turbo_stream.replace("inline_post_form", form_frame_html),
            turbo_stream.prepend("flash_messages", flash_html)
          ]

          if Post.count == 1
            list_html = render_to_string(::Posts::ListFrameComponent.new(posts: [@post]))
            streams.unshift(turbo_stream.replace("posts_list", list_html))
          else
            streams.unshift(turbo_stream.prepend("posts_list_items", new_item_html))
          end

          render turbo_stream: streams
        end
        format.html { redirect_to posts_path, notice: "Post was successfully created." }
      end
    else
      @posts = Post.order(created_at: :desc)
      render Posts::IndexComponent.new(posts: @posts, new_post: @post, form_visible: true), status: :unprocessable_content
    end
  end

  def edit
    render Posts::FormComponent.new(post: @post)
  end

  def update
    if @post.update(post_params)
      respond_to do |format|
        format.turbo_stream do
          row_html = render_to_string(::Posts::RowComponent.new(post: @post))
          flash_html = '<p class="flash flash-notice">Post was successfully updated.</p>'.html_safe
          render turbo_stream: [
            turbo_stream.replace("post_#{@post.id}_row", row_html),
            turbo_stream.prepend("flash_messages", flash_html)
          ]
        end
        format.html { redirect_to @post, notice: "Post was successfully updated." }
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "post_#{@post.id}_row",
            render_to_string(::Posts::RowComponent.new(post: @post, form_visible: true))
          ), status: :unprocessable_content
        end
        format.html do
          render Posts::ShowComponent.new(post: @post, form_visible: true), status: :unprocessable_content
        end
      end
    end
  end

  def destroy
    @post.destroy!
    redirect_to posts_path, notice: "Post was successfully deleted."
  end

  private

  def set_post
    @post = Post.find(params[:id])
  end

  def post_params
    params.require(:post).permit(:title, :body)
  end
end
