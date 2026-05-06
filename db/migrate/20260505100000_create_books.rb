# frozen_string_literal: true

class CreateBooks < ActiveRecord::Migration[8.1]
  def change
    create_table(:books, id: :uuid) do |t|
      t.string(:title, null: false)
      t.text(:description)
      t.jsonb(:details, null: false, default: {})
      t.string(:isbn, null: false)
      t.references(:category, type: :uuid, null: false, foreign_key: true)

      t.timestamps
    end

    add_index(:books, :isbn, unique: true)
  end
end
