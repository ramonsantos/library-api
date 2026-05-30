# frozen_string_literal: true

class Admin::LoanSerializer
  include JSONAPI::Serializer

  attributes(:borrowed_at, :expected_return_at, :returned_at)

  belongs_to :reader
  belongs_to :book_copy
end
