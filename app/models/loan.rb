# frozen_string_literal: true

class Loan < ApplicationRecord
  MAX_BORROWED_BOOKS = 3

  belongs_to :reader
  belongs_to :book_copy, -> { with_deleted }, inverse_of: :loans

  scope :active, -> { where(returned_at: nil) }

  validates :borrowed_at, presence: true
  validates :expected_return_at, presence: true
  validate :book_copy_must_be_available, on: :create
  validate :reader_must_not_exceed_borrow_limit, on: :create

  def self.register!(reader:, book_copy:)
    transaction do
      borrowed_at = Time.current
      loan = create!(
        reader: reader,
        book_copy: book_copy,
        borrowed_at: borrowed_at,
        expected_return_at: borrowed_at + 7.days
      )
      book_copy.borrowed!
      loan
    end
  end

  def return!
    transaction do
      errors.add(:returned_at, :already_returned) if returned_at.present?
      raise ActiveRecord::RecordInvalid, self if errors.any?

      update!(returned_at: Time.current)
      book_copy.available!
      self
    end
  end

  private

  def book_copy_must_be_available
    return if book_copy.blank?
    return if book_copy.available?

    errors.add(:book_copy, :book_copy_not_available)
  end

  def reader_must_not_exceed_borrow_limit
    return if reader.blank?
    return if reader.loans.active.count < MAX_BORROWED_BOOKS

    errors.add(:reader, :too_many_borrowed_books)
  end
end
