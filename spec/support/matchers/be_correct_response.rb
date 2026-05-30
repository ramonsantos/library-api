# frozen_string_literal: true

RSpec::Matchers.define(:be_correct_response) do |expected_status, expected_body|
  match do |actual|
    status_check = expect(actual).to have_http_status(expected_status)
    body_check = JSON.parse(actual.body, symbolize_names: true) == expected_body

    status_check && body_check
  end
end
