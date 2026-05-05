# frozen_string_literal: true

FactoryBot.define do
  factory :author do
    name { 'Maria Silva' }
    nationality { 'Brasileira' }
    biography { 'Nascida em 1990, Maria Silva é uma escritora brasileira de história.' }
  end
end
