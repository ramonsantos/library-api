# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Reader::SessionsController, type: :request do
  let(:headers) { v1_base_headers }

  describe 'POST /v1/reader/sign_in' do
    subject(:request) { post(reader_sign_in_path, headers: headers, params: params, as: :json) }

    let(:params) do
      {
        reader_user: {
          email: email,
          password: password
        }
      }
    end

    before { create(:reader_user) }

    context 'when success' do
      let(:email) { 'user.test@gmail.com' }
      let(:password) { '123456' }

      before { request }

      it 'returns a 201 status code and a JWT' do
        expect(response).to have_http_status(:created)
        expect(parsed_response[:data][:token]).to match(/[a-zA-Z0-9\-_]+?\.[a-zA-Z0-9\-_]+?\.[a-zA-Z0-9\-_]+$/)
      end
    end

    context 'when error' do
      context 'when Unauthorized Error' do
        let(:email) { 'user123@gmail.com' }
        let(:password) { 'as123456' }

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

        before { request }

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)

          expect(parsed_response).to eq(expected_body)
        end
      end
    end
  end
end
