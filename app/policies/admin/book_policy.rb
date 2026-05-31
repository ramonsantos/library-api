# frozen_string_literal: true

class Admin::BookPolicy < ApplicationPolicy
  def index?
    user.library_manager? || user.operator?
  end

  def show?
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
