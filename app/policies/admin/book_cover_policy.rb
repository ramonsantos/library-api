# frozen_string_literal: true

class Admin::BookCoverPolicy < ApplicationPolicy
  def update?
    user.library_manager?
  end
end
