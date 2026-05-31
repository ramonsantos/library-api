# frozen_string_literal: true

class Admin::ReaderPolicy < ApplicationPolicy
  def create?
    user.operator?
  end
end
