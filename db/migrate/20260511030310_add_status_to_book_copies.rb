# frozen_string_literal: true

class AddStatusToBookCopies < ActiveRecord::Migration[8.1]
  def change
    add_column(:book_copies, :status, :book_copies__status_enum, default: 'available', null: false)
  end
end
