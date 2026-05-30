# frozen_string_literal: true

FactoryBot.define do
  factory :reader do
    name { 'João da Silva' }
    email { 'joao.silva@example.com' }
    cpf { '88073706032' }
    card_number { SecureRandom.uuid }
    preferences { { 'theme' => 'dark' } }
    current_borrowed_book_copy_ids { [] }
  end
end
