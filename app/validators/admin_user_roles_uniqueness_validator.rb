# frozen_string_literal: true

class AdminUserRolesUniquenessValidator < ActiveModel::Validator
  def validate(record)
    return if record.roles.blank?
    return if record.roles.uniq.size == record.roles.size

    record.errors.add(:roles, 'contains duplicate values')
  end
end
