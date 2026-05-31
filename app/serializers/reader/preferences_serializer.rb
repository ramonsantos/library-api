# frozen_string_literal: true

class Reader::PreferencesSerializer
  include JSONAPI::Serializer

  set_type :reader_preferences

  attribute :preferences do |reader|
    reader.preferences || {}
  end
end
