# frozen_string_literal: true

class CreateJwtDenyLists < ActiveRecord::Migration[8.1]
  def change
    create_table(:jwt_deny_lists, id: :uuid) do |t|
      t.string(:jti, null: false)
      t.datetime(:exp, null: false)

      t.timestamps
    end

    add_index(:jwt_deny_lists, :jti, unique: true)
  end
end
