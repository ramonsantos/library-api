# frozen_string_literal: true

class V1::Reader::SessionsController < Devise::SessionsController
  respond_to :json

  # POST /v1/reader/sign_in
  def create
    self.resource = warden.authenticate(auth_options)

    raise Errors::UnauthorizedError, 'Invalid email or password' if resource.blank?

    sign_in(resource_name, resource)
    respond_with(resource)
  end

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
