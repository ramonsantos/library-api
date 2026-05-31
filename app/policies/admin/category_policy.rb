# frozen_string_literal: true

class Admin::CategoryPolicy < ApplicationPolicy
  def index?
    user.library_manager?
  end

  def create?
    user.library_manager?
  end

  def update?
    user.library_manager?
  end

  def destroy?
    user.library_manager?
  end
end
