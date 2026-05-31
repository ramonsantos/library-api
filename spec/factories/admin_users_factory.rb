# frozen_string_literal: true

FactoryBot.define do
  factory :admin_user do
    email { 'marcos.ferreira@email.com' }
    password { '123456' }
    roles { ['library_manager', 'operator'] }

    trait :library_manager do
      roles { ['library_manager'] }
    end

    trait :operator do
      roles { ['operator'] }
    end

    trait :without_roles do
      roles { [] }
    end
  end
end
