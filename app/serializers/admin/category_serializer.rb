# frozen_string_literal: true

class Admin::CategorySerializer
  include JSONAPI::Serializer

  attributes(:name, :code)
end
