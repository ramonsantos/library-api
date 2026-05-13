# frozen_string_literal: true

class FailureApp < Devise::FailureApp
  def respond
    json_api_error_response
  end

  def json_api_error_response
    self.status        = :unauthorized
    self.content_type  = 'application/json'
    self.response_body = { errors: build_unauthorized_body }.to_json
  end

  private

  def build_unauthorized_body
    [
      {
        title: 'Unauthorized',
        detail: 'Invalid email or password',
        code: :unauthorized,
        source: {}
      }
    ]
  end
end
