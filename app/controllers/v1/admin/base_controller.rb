# frozen_string_literal: true

class V1::Admin::BaseController < ApplicationController
  include Pundit::Authorization

  before_action :authenticate_admin_user!
  before_action :authorize_action

  private

  def authorize_action
    controller_resource = self.class.name.demodulize.sub('Controller', '').singularize.underscore.to_sym
    authorize([:admin, controller_resource])
  end

  def pundit_user
    current_admin_user
  end
end
