# frozen_string_literal: true

class V1::Admin::BookCopiesController < ApplicationController
  before_action :authenticate_admin_user!

  # POST /admin/books/:book_id/book_copies
  def create
    book_copy = book.book_copies.create!(book_copy_params)

    render(json: Admin::BookCopySerializer.new(book_copy), status: :created)
  rescue ActiveRecord::RecordNotUnique => error
    raise Errors::ConflictError.new(error.message, 'book_copy')
  end

  private

  def book
    @book ||= fetch_book
  end

  def fetch_book
    Book.find(params[:book_id])
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('Book not found', 'Book', 'id')
  end

  def book_copy_params
    params.require(:data).require(:attributes).permit(:rfid_tag)
  end
end
