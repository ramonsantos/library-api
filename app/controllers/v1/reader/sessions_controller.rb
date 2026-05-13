# frozen_string_literal: true

class V1::Reader::SessionsController < Devise::SessionsController
  respond_to :json

  private

  def respond_with(_resource, _opts = {})
    render(json: { data: { token: jwt_token } }, status: :created)
  end

  def respond_to_on_destroy(_)
    head(:no_content)
  end

  def jwt_token
    request.env['warden-jwt_auth.token']
  end
end
