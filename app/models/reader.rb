# frozen_string_literal: true

class Reader < ApplicationRecord
  has_one :reader_user, dependent: :destroy, inverse_of: :reader
  has_many :loans, dependent: :restrict_with_exception

  scope :active, -> { where(deactivated_at: nil) }

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :cpf, presence: true, uniqueness: true, unless: :deactivated?
  validates :card_number, presence: true, uniqueness: true

  def active?
    deactivated_at.nil?
  end

  def deactivated?
    !active?
  end

  def deactivate!
    errors.add(:deactivated_at, :already_deactivated) if deactivated_at.present?
    raise ActiveRecord::RecordInvalid, self if errors.any?

    update!(deactivated_at: Time.current)
    DeactivateReaderJob.perform_later(id)
    self
  end
end
