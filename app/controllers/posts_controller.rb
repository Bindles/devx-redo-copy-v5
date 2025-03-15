class PostsController < ApplicationController
  before_action :set_post, only: %i[ show edit update destroy ]
  # before_action :authenticate_user!, except: [:index, :show]
  include Pagy::Backend

  # GET /posts/:id/comments
  def comments
    @post = Post.find(params[:id])
    @comments = params[:limit] ? @post.comments.order(created_at: :desc).limit(params[:limit].to_i) : @post.comments
    render partial: "posts/list", locals: { comments: @comments, all_loaded: !params[:limit] }
  end

  # GET /posts or /posts.json
  def index
    # raise "e"
    @posts = Post.all
    # @pagy, @comments = pagy(@post.comments.order(created_at: :desc), items: 3)
  end

  # GET /posts/1 or /posts/1.json


  def show
    @post = Post.find(params[:id])
    @pagy, @comments = pagy(@post.comments.order(created_at: :desc), items: 3)
    console
    raise "e"
  end


  # GET /posts/new
  def new
    @post = Post.new
  end

  # GET /posts/1/edit
  def edit
  end

  # POST /posts or /posts.json
  def create
    @post = current_user.posts.build(post_params)

    respond_to do |format|
      if @post.save
        format.html { redirect_to posts_path, notice: "Post was successfully created." }
        format.json { render :index, status: :created, location: @post }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @post.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /posts/1 or /posts/1.json
  def update
    respond_to do |format|
      if @post.update(post_params)
        format.html { redirect_to @post, notice: "Post was successfully updated." }
        format.json { render :show, status: :ok, location: @post }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @post.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /posts/1 or /posts/1.json
  def destroy
    @post.destroy!

    respond_to do |format|
      format.html { redirect_to posts_path, status: :see_other, notice: "Post was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_post
      @post = Post.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through.
    def post_params
      params.expect(post: [ :title, :body ])
    end
end
