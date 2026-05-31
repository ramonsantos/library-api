# frozen_string_literal: true

class BookCopyDiscardService < ApplicationService
  DISCARD_STATUSES = ['lost', 'discarded'].freeze

  def initialize(book_copy:, status:)
    super()
    @book_copy = book_copy
    @status = status.to_s
  end

  private

  attr_reader :book_copy, :status

  def call
    validate_discard_status!

    book_copy.transaction do
      return_active_loan_if_borrowed
      book_copy.update!(status: status)
      book_copy.destroy
    end
  end

  def return_active_loan_if_borrowed
    return unless book_copy.borrowed?

    active_loan = book_copy.loans.active.first
    return if active_loan.blank?

    active_loan.return!
  end

  def validate_discard_status!
    return if DISCARD_STATUSES.include?(status)

    book_copy.errors.add(:status, :invalid_discard_status)
    raise ActiveRecord::RecordInvalid, book_copy
  end
end
