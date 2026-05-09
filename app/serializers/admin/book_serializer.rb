# frozen_string_literal: true

class Admin::BookSerializer
  include JSONAPI::Serializer

  attributes(:title, :isbn, :description, :details)

  has_one :category
  has_many :authors
end
