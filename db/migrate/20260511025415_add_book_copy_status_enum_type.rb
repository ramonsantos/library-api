# frozen_string_literal: true

class AddBookCopyStatusEnumType < ActiveRecord::Migration[8.1]
  def change
    create_enum(
      :book_copies__status_enum,
      [
        'available',
        'borrowed',
        'lost',
        'discarded'
      ]
    )
  end
end
