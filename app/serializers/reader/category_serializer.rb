# frozen_string_literal: true

class Reader::CategorySerializer
  include JSONAPI::Serializer

  attributes(:name, :code)
end
