# frozen_string_literal: true

class BookCopy < ApplicationRecord
  belongs_to :book
  has_many :loans, dependent: :restrict_with_exception

  validates :rfid_tag, presence: true, uniqueness: true

  enum :status, {
    available: 'available',
    borrowed: 'borrowed',
    lost: 'lost',
    discarded: 'discarded'
  }
end
