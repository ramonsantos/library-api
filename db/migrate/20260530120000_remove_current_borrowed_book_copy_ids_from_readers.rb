# frozen_string_literal: true

class RemoveCurrentBorrowedBookCopyIdsFromReaders < ActiveRecord::Migration[8.1]
  def change
    remove_check_constraint(:readers, name: 'readers_current_borrowed_book_copy_ids_max_three')
    remove_column(:readers, :current_borrowed_book_copy_ids, :uuid, array: true, default: [], null: false)
  end
end
