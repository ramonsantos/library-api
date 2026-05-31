# frozen_string_literal: true

class DeactivateReaderJob < ApplicationJob
  queue_as :default

  def perform(reader_id)
    reader = Reader.find(reader_id)
    return unless reader.deactivated?

    reader.transaction do
      reader.reader_user&.destroy!
      reader.update!(cpf: nil)
    end
  end
end
