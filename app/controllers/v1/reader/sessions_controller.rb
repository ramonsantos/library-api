# frozen_string_literal: true

class V1::Reader::SessionsController < Devise::SessionsController
  respond_to :json

  before_action :reject_deactivated_reader!, only: [:create]

  def create
    super
  end

  private

  def reject_deactivated_reader!
    email = params.dig(:reader_user, :email)
    password = params.dig(:reader_user, :password)
    reader_user = ReaderUser.find_by(email: email)

    return if reader_user.blank?
    return unless reader_user.valid_password?(password)
    return if reader_user.reader.reload.active?

    render(
      json: { errors: [Api::I18nErrorEntry.build('api_error.unauthorized.invalid_credentials', source: {})] },
      status: :unauthorized
    )
  end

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
