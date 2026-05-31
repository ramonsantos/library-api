# frozen_string_literal: true

class Reader::LoanSerializer
  include JSONAPI::Serializer

  attributes(:borrowed_at, :expected_return_at, :returned_at)

  belongs_to :book_copy, serializer: Reader::BookCopySerializer
end
