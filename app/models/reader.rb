# frozen_string_literal: true

class Reader < ApplicationRecord
  has_one :reader_user, dependent: :destroy, inverse_of: :reader
  has_many :loans, dependent: :restrict_with_exception

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :cpf, presence: true, uniqueness: true
  validates :card_number, presence: true, uniqueness: true

  validates_with MaxBorrowedBooksValidator
end
