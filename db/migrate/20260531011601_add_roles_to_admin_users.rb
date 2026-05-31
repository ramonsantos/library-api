# frozen_string_literal: true

class AddRolesToAdminUsers < ActiveRecord::Migration[8.1]
  def change
    add_column(:admin_users, :roles, :string, array: true, default: [], null: false)
  end
end
