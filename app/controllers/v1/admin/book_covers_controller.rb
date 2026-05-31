# frozen_string_literal: true

class V1::Admin::BookCoversController < V1::Admin::BaseController
  include Admin::FetchResource

  def update
    book.cover_image.attach(cover_file)
    book.save!

    render(json: Admin::BookSerializer.new(book))
  end

  private

  def book
    @book ||= fetch_book
  end

  def fetch_book
    fetch_record(Book, params[:book_id], message: 'Book not found', model_name: 'Book')
  end

  def cover_file
    params.require(:cover)
  end
end
