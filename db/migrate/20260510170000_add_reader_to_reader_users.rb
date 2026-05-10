# frozen_string_literal: true

class AddReaderToReaderUsers < ActiveRecord::Migration[8.1]
  def change
    add_reference(
      :reader_users,
      :reader,
      null: true,
      foreign_key: true,
      type: :uuid,
      index: { unique: true }
    )
  end
end
