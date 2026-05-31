# frozen_string_literal: true

class Admin::BookCopyPolicy < ApplicationPolicy
  def create?
    user.library_manager?
  end

  def discard?
    user.library_manager?
  end
end
