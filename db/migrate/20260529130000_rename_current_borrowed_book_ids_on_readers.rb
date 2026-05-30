# frozen_string_literal: true

class RenameCurrentBorrowedBookIdsOnReaders < ActiveRecord::Migration[8.1]
  def change
    remove_check_constraint(:readers, name: 'readers_current_borrowed_book_ids_max_three')

    rename_column(:readers, :current_borrowed_book_ids, :current_borrowed_book_copy_ids)

    add_check_constraint(
      :readers,
      'cardinality(current_borrowed_book_copy_ids) <= 3',
      name: 'readers_current_borrowed_book_copy_ids_max_three'
    )
  end
end
