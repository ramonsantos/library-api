# frozen_string_literal: true

class Category < ApplicationRecord
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true

  scope :by_name_prefix_filter, lambda { |term|
    next all if term.blank?

    where('categories.name ILIKE ?', "#{term}%")
  }
end
