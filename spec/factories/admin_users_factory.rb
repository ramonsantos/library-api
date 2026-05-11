# frozen_string_literal: true

FactoryBot.define do
  factory :admin_user do
    email { 'marcos.ferreira@email.com' }
    password { '123456' }
  end
end
