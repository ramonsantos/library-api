# frozen_string_literal: true

class CreateBookCopies < ActiveRecord::Migration[8.1]
  def change
    create_table(:book_copies, id: :uuid) do |t|
      t.references(:book, null: false, foreign_key: true, type: :uuid)
      t.string(:rfid_tag, null: false)

      t.timestamps(null: false)
    end

    add_index(:book_copies, :rfid_tag, unique: true)
  end
end
