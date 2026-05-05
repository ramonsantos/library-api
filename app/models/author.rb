# frozen_string_literal: true

class Author < ApplicationRecord
  validates :name, presence: true

  scope :by_name_prefix_filter, lambda { |term|
    next all if term.blank?

    where('authors.name ILIKE ?', "#{term}%")
  }
end
