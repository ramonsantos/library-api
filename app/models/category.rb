# frozen_string_literal: true

class Category < ApplicationRecord
  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true

  scope :by_name_prefix_filter, lambda { |sanitized_pattern|
    next all if sanitized_pattern.blank?

    where('categories.name ILIKE ?', "#{sanitized_pattern}%")
  }

  scope :ordered_by_name, -> { order(:name) }
end
