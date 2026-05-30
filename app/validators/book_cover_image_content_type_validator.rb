# frozen_string_literal: true

class BookCoverImageContentTypeValidator < ActiveModel::Validator
  ALLOWED_BOOK_COVER_IMAGE_TYPES = ['image/png', 'image/jpeg'].freeze

  def validate(record)
    blob = record.cover_image.blob
    return if blob.blank?
    return if blob.content_type.present? && ALLOWED_BOOK_COVER_IMAGE_TYPES.include?(blob.content_type)

    record.errors.add(:cover_image, :invalid_cover_image_type)
  end
end
