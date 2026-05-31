# frozen_string_literal: true

class AdminUserRolesAllowedValuesValidator < ActiveModel::Validator
  ALLOWED_ROLES = ['library_manager', 'operator'].freeze

  def validate(record)
    return if record.roles.blank?

    invalid_roles = record.roles - ALLOWED_ROLES
    return if invalid_roles.empty?

    record.errors.add(:roles, 'contains invalid values')
  end
end
