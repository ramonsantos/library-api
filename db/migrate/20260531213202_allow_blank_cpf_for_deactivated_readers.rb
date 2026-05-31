# frozen_string_literal: true

class AllowBlankCpfForDeactivatedReaders < ActiveRecord::Migration[8.1]
  def change
    remove_index(:readers, :cpf)
    change_column_null(:readers, :cpf, true)
    add_index(:readers, :cpf, unique: true, where: 'cpf IS NOT NULL')
  end
end
