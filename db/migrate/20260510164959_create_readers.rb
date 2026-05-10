# frozen_string_literal: true

class CreateReaders < ActiveRecord::Migration[8.1]
  def change
    create_table(:readers, id: :uuid) do |t|
      t.string(:name, null: false)
      t.string(:email, null: false)
      t.string(:cpf, null: false, limit: 11)
      t.uuid(:card_number, null: false)
      t.hstore(:preferences, null: false, default: {})
      t.uuid(:current_borrowed_book_ids, array: true, null: false, default: [])

      t.timestamps(null: false)
    end

    add_index(:readers, :cpf, unique: true)
    add_index(:readers, :card_number, unique: true)
    add_index(:readers, :email, unique: true)
  end
end
