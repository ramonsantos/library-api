# frozen_string_literal: true

class ChangeReaderUsersReaderIdNull < ActiveRecord::Migration[8.1]
  def change
    change_column_null(:reader_users, :reader_id, false)
  end
end
