# frozen_string_literal: true

class Admin::BookCopySerializer
  include JSONAPI::Serializer

  attributes(:rfid_tag, :status)

  has_one :book, serializer: BookSerializer
end
