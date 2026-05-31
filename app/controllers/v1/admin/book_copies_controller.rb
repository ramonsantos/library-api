# frozen_string_literal: true

class V1::Admin::BookCopiesController < V1::Admin::BaseController
  include Admin::FetchResource

  # POST /admin/books/:book_id/book_copies
  def create
    book_copy = book.book_copies.create!(book_copy_params)

    render(json: Admin::BookCopySerializer.new(book_copy), status: :created)
  end

  private

  def book
    @book ||= fetch_book
  end

  def fetch_book
    fetch_record(Book, params[:book_id], message: 'Book not found', model_name: 'Book')
  end

  def book_copy_params
    params.require(:data).require(:attributes).permit(:rfid_tag)
  end
end
