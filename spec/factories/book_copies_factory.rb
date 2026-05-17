# frozen_string_literal: true

FactoryBot.define do
  factory :book_copy do
    book

    status { :available }
    rfid_tag { SecureRandom.hex(10) }
  end
end
