# frozen_string_literal: true

require 'rails_helper'

RSpec.describe FailureApp do
  describe '#respond' do
    subject(:rack_response) { described_class.call(env) }

    let(:status) { rack_response[0] }
    let(:headers) { rack_response[1] }
    let(:parsed_body) { JSON.parse(rack_response[2].each.to_a.join, symbolize_names: true) }

    let(:env) do
      Rack::MockRequest.env_for(
        '/admin/sign_in',
        'CONTENT_TYPE' => 'application/json',
        'HTTP_ACCEPT' => 'application/json'
      ).tap { |rack_env| rack_env['warden.options'] = { scope: :admin_user } }
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Unauthorized',
            detail: 'Invalid email or password',
            code: 'unauthorized',
            source: {}
          }
        ]
      }
    end

    it 'returns unauthorized JSON API error response' do
      expect(status).to eq(401)
      expect(headers['Content-Type']).to start_with('application/json')
      expect(parsed_body).to eq(expected_body)
    end
  end
end
