# frozen_string_literal: true

FactoryBot.define do
  factory :reader_user do
    reader

    email { reader.email }
    password { '123456' }
  end
end
