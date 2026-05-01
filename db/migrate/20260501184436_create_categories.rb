# frozen_string_literal: true

class CreateCategories < ActiveRecord::Migration[8.1]
  def change
    create_table(:categories, id: :uuid) do |t|
      t.string(:name)
      t.string(:code)

      t.timestamps
    end

    add_index(:categories, :code, unique: true)
    add_index(:categories, :name, unique: true)
  end
end
