# frozen_string_literal: true

class Admin::LoanPolicy < ApplicationPolicy
  def index?
    user.library_manager? || user.operator?
  end

  def create?
    user.operator?
  end

  def return?
    user.operator?
  end
end
