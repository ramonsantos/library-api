# frozen_string_literal: true

class Book < ApplicationRecord
  belongs_to :category

  has_many :book_authors, dependent: :delete_all
  has_many :authors, through: :book_authors
  has_many :book_copies, dependent: :restrict_with_error

  has_one_attached :cover_image

  validates :authors, presence: true
  validates :title, presence: true
  validates :isbn, presence: true, uniqueness: true

  validates_with BookCoverImageContentTypeValidator, if: -> { cover_image.attached? }
  validates_with BookCoverImageSizeValidator, if: -> { cover_image.attached? }
end
