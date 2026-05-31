# frozen_string_literal: true

class AdminUser < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise(
    :database_authenticatable,
    :registerable,
    :validatable,
    :jwt_authenticatable,
    jwt_revocation_strategy: JwtDenyList
  )

  validates_with AdminUserRolesAllowedValuesValidator
  validates_with AdminUserRolesUniquenessValidator

  def library_manager?
    roles.include?('library_manager')
  end

  def operator?
    roles.include?('operator')
  end
end
