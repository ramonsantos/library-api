# frozen_string_literal: true

FactoryBot.define do
  factory :category do
    name { 'História' }
    code { 'historia' }

    factory :geography_category do
      name { 'Geografia' }
      code { 'geografia' }
    end

    factory :english_category do
      name { 'Lingua Inglesa' }
      code { 'lingua_inglesa' }
    end

    factory :spanish_category do
      name { 'Lingua Espanhola' }
      code { 'lingua_espanhola' }
    end

    factory :russian_category do
      name { 'Lingua Russa' }
      code { 'lingua_russa' }
    end
  end
end
