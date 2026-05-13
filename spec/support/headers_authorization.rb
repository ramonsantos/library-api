# frozen_string_literal: true

require 'devise/jwt/test_helpers'

module HeadersAuthorization
  def headers_authorization(headers, user)
    Devise::JWT::TestHelpers.auth_headers(headers, user)
  end
end
