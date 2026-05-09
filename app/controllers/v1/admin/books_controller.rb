# frozen_string_literal: true

class V1::Admin::BooksController < ApplicationController
  # GET /admin/books/:id
  def show
    render(json: Admin::BookSerializer.new(book))
  end

  # POST /admin/books
  def create
    book = Book.new(book_attributes)
    book.category = Category.find(category_id_from_params)
    book.authors = Author.find(author_ids_from_params)

    book.save!

    render(json: Admin::BookSerializer.new(book), status: :created)
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'book')
  end

  # PATCH /admin/books/:id
  def update
    book.update!(book_update_params)

    render(json: Admin::BookSerializer.new(book))
  end

  # DELETE /admin/books/:id
  def destroy
    book.destroy!

    head(:no_content)
  end

  private

  def book
    @book ||= fetch_book
  end

  def fetch_book
    Book.find(params[:id])
  end

  def book_attributes
    params.require(:data).require(:attributes).permit(:title, :isbn, :description, details: {})
  end

  def book_update_params
    params.require(:data).require(:attributes).permit(:title, :description, details: {})
  end

  def category_id_from_params
    params.require(:data).require(:relationships).require(:category).require(:data).require(:id)
  end

  def author_ids_from_params
    params.dig(:data, :relationships, :authors)[:data].pluck(:id)
  end
end
