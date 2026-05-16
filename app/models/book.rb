# frozen_string_literal: true

class Book < ApplicationRecord
  MAX_COVER_IMAGE_BYTES = 2.megabytes
  ALLOWED_COVER_IMAGE_TYPES = %w[image/png image/jpeg].freeze

  belongs_to :category

  has_many :book_authors, dependent: :delete_all
  has_many :authors, through: :book_authors
  has_many :book_copies, dependent: :restrict_with_error

  has_one_attached :cover_image

  validates :authors, presence: true
  validates :title, presence: true
  validates :isbn, presence: true, uniqueness: true

  validate :cover_image_must_be_acceptable, if: -> { cover_image.attached? }

  private

  def cover_image_must_be_acceptable
    blob = cover_image.blob
    return if blob.blank?

    unless blob.content_type.present? && ALLOWED_COVER_IMAGE_TYPES.include?(blob.content_type)
      errors.add(:cover_image, :invalid_cover_image_type)
      return
    end

    return if blob.byte_size <= MAX_COVER_IMAGE_BYTES

    errors.add(:cover_image, :invalid_cover_image_size)
  end
end
