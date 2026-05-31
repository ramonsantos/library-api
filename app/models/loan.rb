# frozen_string_literal: true

class Loan < ApplicationRecord
  MAX_BORROWED_BOOKS = 3

  belongs_to :reader
  belongs_to :book_copy, -> { with_deleted }, inverse_of: :loans

  scope :active, -> { where(returned_at: nil) }

  scope :by_active_filter, lambda { |value|
    next all if value.blank?

    ActiveModel::Type::Boolean.new.cast(value) ? active : where.not(returned_at: nil)
  }

  scope :by_reader_id_filter, lambda { |reader_id|
    next all if reader_id.blank?

    where(reader_id: reader_id)
  }

  scope :by_book_copy_id_filter, lambda { |book_copy_id|
    next all if book_copy_id.blank?

    where(book_copy_id: book_copy_id)
  }

  validates :borrowed_at, presence: true
  validates :expected_return_at, presence: true
  validate :book_copy_must_be_available, on: :create
  validate :reader_must_not_exceed_borrow_limit, on: :create
  validate :reader_must_be_active, on: :create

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

  def reader_must_be_active
    return if reader.blank? || reader.active?

    errors.add(:reader, :reader_inactive)
  end
end
