# frozen_string_literal: true

class Category < ApplicationRecord
  has_many :books, dependent: :restrict_with_exception

  validates :code, presence: true, uniqueness: true
  validates :name, presence: true, uniqueness: true

  scope :by_name_prefix_filter, lambda { |term|
    next all if term.blank?

    safe_term = ActiveRecord::Base.sanitize_sql_like(term.strip)
    where('categories.name ILIKE ?', "#{safe_term}%")
  }
end
