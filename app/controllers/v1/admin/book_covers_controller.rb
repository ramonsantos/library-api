# frozen_string_literal: true

class V1::Admin::BookCoversController < ApplicationController
  before_action :authenticate_admin_user!

  def update
    unless allowed_cover_content_type?(cover_file)
      render(
        json: {
          errors: [
            {
              title: 'Unsupported media type',
              detail: I18n.t('api_error.record_invalid.invalid_cover_image_type.detail'),
              code: 'invalid_cover_image_type',
              source: { pointer: '/data/attributes/cover_image' }
            }
          ]
        },
        status: :unsupported_media_type
      )
      return
    end

    book.cover_image.attach(cover_file)
    book.save!

    render(json: Admin::BookSerializer.new(book))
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

  def cover_file
    params.require(:cover)
  end

  def allowed_cover_content_type?(file)
    type = Marcel::MimeType.for(Pathname.new(file.path), name: file.original_filename) || file.content_type
    BookCoverImageContentTypeValidator::ALLOWED_BOOK_COVER_IMAGE_TYPES.include?(type.to_s)
  end
end
