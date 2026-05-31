# frozen_string_literal: true

class AddDeactivatedAtToReaders < ActiveRecord::Migration[8.1]
  def change
    add_column(:readers, :deactivated_at, :datetime)
  end
end
