class BooksController < ApplicationController
  before_action :authenticate_user!
  before_action :set_book, only: [:show, :edit, :update, :destroy]

  def autocomplete_title
    query = params[:q].to_s.strip
    if query.present?
      titles = current_user.books
        .where("title ILIKE ?", "%#{query}%")
        .distinct
        .limit(10)
        .pluck(:title)
      render json: titles
    else
      render json: []
    end
  end

  def autocomplete_author
    query = params[:q].to_s.strip
    if query.present?
      authors = current_user.books
        .where("author ILIKE ?", "%#{query}%")
        .where.not(author: [nil, ""])
        .distinct
        .limit(10)
        .pluck(:author)
      render json: authors
    else
      render json: []
    end
  end

  def index
    @books = current_user.books.order(created_at: :desc)
  end

  def show
  end

  def new
    @book = current_user.books.build
  end

  def edit
  end

  def create
    @book = current_user.books.build(book_params)
    if @book.save
      redirect_to @book, notice: "Book was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @book.update(book_params)
      redirect_to @book, notice: "Book was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @book.destroy
    redirect_to books_url, notice: "Book was successfully destroyed."
  end

  private

  def set_book
    @book = current_user.books.find(params[:id])
  end

  def book_params
    params.require(:book).permit(:title, :author, :status, :rating, :notes)
  end
end
