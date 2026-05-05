# frozen_string_literal: true

class Admin::AuthorSerializer
  include JSONAPI::Serializer

  attributes(:name, :nationality, :biography)
end
