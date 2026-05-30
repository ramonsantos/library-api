# frozen_string_literal: true

FactoryBot.define do
  factory :loan do
    reader
    book_copy

    borrowed_at { Time.current }
    expected_return_at { borrowed_at + 7.days }
    returned_at { nil }

    trait :returned do
      returned_at { Time.current }
    end
  end
end
