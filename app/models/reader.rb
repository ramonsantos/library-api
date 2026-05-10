# frozen_string_literal: true

class Reader < ApplicationRecord
  MAX_BORROWED_BOOKS = 3

  has_one :reader_user, dependent: :destroy, inverse_of: :reader

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :cpf, presence: true, uniqueness: true
  validates :card_number, presence: true, uniqueness: true
  validate :current_borrowed_book_ids_within_limit

  private

  def current_borrowed_book_ids_within_limit
    ids = current_borrowed_book_ids
    return if ids.blank?

    return unless ids.size > MAX_BORROWED_BOOKS

    errors.add(:current_borrowed_book_ids, "cannot have more than #{MAX_BORROWED_BOOKS} items")
  end
end
