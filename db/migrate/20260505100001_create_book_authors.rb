# frozen_string_literal: true

class CreateBookAuthors < ActiveRecord::Migration[8.1]
  def change
    create_table(:book_authors, id: false) do |t|
      t.uuid(:book_id, null: false)
      t.uuid(:author_id, null: false)
    end

    add_foreign_key(:book_authors, :books)
    add_foreign_key(:book_authors, :authors)
    add_index(:book_authors, [:book_id, :author_id], unique: true)
  end
end
