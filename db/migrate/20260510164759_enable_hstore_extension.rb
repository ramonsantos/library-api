# frozen_string_literal: true

class EnableHstoreExtension < ActiveRecord::Migration[8.1]
  def change
    enable_extension('hstore') unless extension_enabled?('hstore')
  end
end
