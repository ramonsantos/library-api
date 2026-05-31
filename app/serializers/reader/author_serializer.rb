# frozen_string_literal: true

class Reader::AuthorSerializer
  include JSONAPI::Serializer

  attributes(:name, :nationality, :biography)
end
