# frozen_string_literal: true

class MaxBorrowedBooksValidator < ActiveModel::Validator
  MAX_BORROWED_BOOKS = 3

  def validate(record)
    ids = record.current_borrowed_book_copy_ids
    return if ids.blank?
    return if ids.size <= MAX_BORROWED_BOOKS

    record.errors.add(:current_borrowed_book_copy_ids, :too_many_borrowed_books)
  end
end
