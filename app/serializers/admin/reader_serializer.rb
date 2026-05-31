# frozen_string_literal: true

class Admin::ReaderSerializer
  include JSONAPI::Serializer

  attributes(:name, :email, :cpf, :card_number, :deactivated_at)
end
