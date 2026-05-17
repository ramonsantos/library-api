# frozen_string_literal: true

FactoryBot.define do
  factory :book do
    sequence(:isbn) { |n| format('978a%09d', n) }

    title { 'Dom Casmurro' }
    description { 'Romance brasileiro.' }
    details { { 'pages' => 256, 'language' => 'pt-BR' } }

    category

    before(:create) do |book|
      book.authors << create(:author) if book.authors.empty?
    end
  end
end
