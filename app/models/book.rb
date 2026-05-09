# frozen_string_literal: true

class Book < ApplicationRecord
  belongs_to :category

  has_many :book_authors, dependent: :delete_all
  has_many :authors, through: :book_authors

  validates :authors, presence: true
  validates :title, presence: true
  validates :isbn, presence: true, uniqueness: true
end
