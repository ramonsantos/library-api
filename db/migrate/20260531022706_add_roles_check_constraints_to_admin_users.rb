# frozen_string_literal: true

class AddRolesCheckConstraintsToAdminUsers < ActiveRecord::Migration[8.1]
  def change
    add_check_constraint(
      :admin_users,
      "roles <@ ARRAY['library_manager', 'operator']::varchar[]",
      name: 'admin_users_roles_allowed_values'
    )
    add_check_constraint(
      :admin_users,
      <<~SQL.squish,
        cardinality(roles) <= 2
        AND (cardinality(roles) < 2 OR roles[1] IS DISTINCT FROM roles[2])
      SQL
      name: 'admin_users_roles_no_duplicates'
    )
  end
end
