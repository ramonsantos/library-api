# frozen_string_literal: true

class BookCopy < ApplicationRecord
  acts_as_paranoid

  belongs_to :book
  has_many :loans, inverse_of: :book_copy

  validates :rfid_tag, presence: true, uniqueness: true

  enum :status, {
    available: 'available',
    borrowed: 'borrowed',
    lost: 'lost',
    discarded: 'discarded'
  }
end
