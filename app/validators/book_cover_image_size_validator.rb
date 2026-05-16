# frozen_string_literal: true

class BookCoverImageSizeValidator < ActiveModel::Validator
  MAX_BOOK_COVER_IMAGE_BYTES = 2.megabytes

  def validate(record)
    blob = record.cover_image.blob
    return if blob.blank?
    return if blob.byte_size <= MAX_BOOK_COVER_IMAGE_BYTES

    record.errors.add(:cover_image, :invalid_cover_image_size)
  end
end
