# frozen_string_literal: true

class ReaderUser < ApplicationRecord
  belongs_to :reader, inverse_of: :reader_user

  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise(
    :database_authenticatable,
    :registerable,
    :validatable,
    :jwt_authenticatable,
    jwt_revocation_strategy: JwtDenyList
  )
end
