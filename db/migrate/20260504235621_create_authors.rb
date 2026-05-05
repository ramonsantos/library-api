# frozen_string_literal: true

class CreateAuthors < ActiveRecord::Migration[8.1]
  def change
    create_table(:authors, id: :uuid) do |t|
      t.string(:name)
      t.string(:nationality)
      t.string(:biography)

      t.timestamps
    end

    add_index(:authors, :name)
  end
end
