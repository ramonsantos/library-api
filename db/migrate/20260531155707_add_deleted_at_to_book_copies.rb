# frozen_string_literal: true

class AddDeletedAtToBookCopies < ActiveRecord::Migration[8.1]
  def change
    add_column(:book_copies, :deleted_at, :datetime)
    add_index(:book_copies, :deleted_at)
  end
end
