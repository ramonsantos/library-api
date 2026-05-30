# frozen_string_literal: true

class FailureApp < Devise::FailureApp
  UNAUTHORIZED_SCOPE = 'api_error.unauthorized.invalid_credentials'

  def respond
    json_api_error_response
  end

  private

  def json_api_error_response
    self.status        = :unauthorized
    self.content_type  = 'application/json'
    self.response_body = { errors: unauthorized_entries }.to_json
  end

  def unauthorized_entries
    [Api::I18nErrorEntry.build(UNAUTHORIZED_SCOPE, source: {})]
  end
end
