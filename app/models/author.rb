# frozen_string_literal: true

class Author < ApplicationRecord
  has_many :book_authors, dependent: :restrict_with_exception
  has_many :books, through: :book_authors

  validates :name, presence: true

  scope :by_name_prefix_filter, lambda { |term|
    next all if term.blank?

    where('authors.name ILIKE ?', "#{term}%")
  }
end
