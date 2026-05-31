# frozen_string_literal: true

class Reader::BookCopySerializer
  include JSONAPI::Serializer

  attributes(:status)

  has_one :book, serializer: BookSerializer
end
