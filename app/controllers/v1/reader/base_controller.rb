# frozen_string_literal: true

class V1::Reader::BaseController < ApplicationController
  before_action :authenticate_reader_user!
  before_action :ensure_reader_active!

  private

  def ensure_reader_active!
    return if current_reader_user.reader.reload.active?

    raise Errors::ForbiddenError.new(reason: :reader_deactivated)
  end
end
