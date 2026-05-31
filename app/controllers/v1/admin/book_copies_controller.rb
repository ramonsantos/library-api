# frozen_string_literal: true

class V1::Admin::BookCopiesController < V1::Admin::BaseController
  include Admin::FetchResource

  # POST /admin/books/:book_id/book_copies
  def create
    book_copy = book.book_copies.create!(book_copy_params)

    render(json: Admin::BookCopySerializer.new(book_copy), status: :created)
  end

  # PATCH /admin/books/:book_id/book_copies/:id/discard
  def discard
    BookCopyDiscardService.call(book_copy: book_copy, status: discard_params[:status])

    head(:no_content)
  end

  private

  def book
    @book ||= fetch_book
  end

  def fetch_book
    fetch_record(Book, params[:book_id], message: 'Book not found', model_name: 'Book')
  end

  def book_copy
    @book_copy ||= fetch_book_copy
  end

  def fetch_book_copy
    BookCopy.find_by!(id: params[:id], book_id: params[:book_id])
  rescue ActiveRecord::RecordNotFound
    raise Errors::NotFoundError.new('BookCopy not found', 'BookCopy', 'id')
  end

  def book_copy_params
    params.require(:data).require(:attributes).permit(:rfid_tag)
  end

  def discard_params
    params.require(:data).require(:attributes).permit(:status)
  end
end
