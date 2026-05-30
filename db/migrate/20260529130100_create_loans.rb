# frozen_string_literal: true

class CreateLoans < ActiveRecord::Migration[8.1]
  def change
    create_table(:loans, id: :uuid) do |t|
      t.references(:reader, null: false, foreign_key: true, type: :uuid)
      t.references(:book_copy, null: false, foreign_key: true, type: :uuid)
      t.datetime(:borrowed_at, null: false)
      t.datetime(:expected_return_at, null: false)
      t.datetime(:returned_at)

      t.timestamps
    end

    add_index(
      :loans, :book_copy_id,
      unique: true,
      where: 'returned_at IS NULL',
      name: 'index_loans_on_book_copy_id_active'
    )
  end
end
