# frozen_string_literal: true

class Loan < ApplicationRecord
  belongs_to :reader
  belongs_to :book_copy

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
      reader.update!(
        current_borrowed_book_copy_ids: reader.current_borrowed_book_copy_ids + [book_copy.id]
      )
      loan
    end
  end

  def return!
    transaction do
      errors.add(:returned_at, :already_returned) if returned_at.present?
      raise ActiveRecord::RecordInvalid, self if errors.any?

      update!(returned_at: Time.current)
      book_copy.available!
      reader.update!(
        current_borrowed_book_copy_ids: reader.current_borrowed_book_copy_ids - [book_copy_id]
      )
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
    return if reader.current_borrowed_book_copy_ids.size < MaxBorrowedBooksValidator::MAX_BORROWED_BOOKS

    errors.add(:reader, :too_many_borrowed_books)
  end
end
