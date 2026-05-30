# frozen_string_literal: true

class AddMaxBorrowedBooksCheckConstraintToReaders < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint(
      :readers,
      'cardinality(current_borrowed_book_ids) <= 3',
      name: 'readers_current_borrowed_book_ids_max_three'
    )
  end
end
