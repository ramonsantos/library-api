# frozen_string_literal: true

class Admin::LoanPolicy < ApplicationPolicy
  def create?
    user.operator?
  end

  def return?
    user.operator?
  end
end
