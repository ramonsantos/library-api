# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Reader::SessionsController, type: :request do
  let(:headers) { v1_base_headers }
  let(:reader_user) { create(:reader_user, email: 'joao.silva@example.com') }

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

    context 'when success' do
      let(:email) { 'joao.silva@example.com' }
      let(:password) { '123456' }

      before do
        reader_user
        request
      end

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

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when the reader is deactivated' do
        let(:email) { 'joao.silva@example.com' }
        let(:password) { '123456' }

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

        before do
          reader_user
          reader_user.reader.update!(deactivated_at: Time.current)
          request
        end

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end
    end
  end

  describe 'DELETE /v1/reader/sign_out' do
    subject(:request) { delete(reader_sign_out_path, headers: headers) }

    let(:sign_in_params) do
      {
        reader_user: {
          email: reader_user.email,
          password: '123456'
        }
      }
    end

    let(:headers) do
      {
        'Content-Type'  => 'application/json',
        'X-version'     => 'v1',
        'Authorization' => "Bearer #{jwt_token}"
      }
    end

    let(:jwt_token) do
      post(reader_sign_in_path, headers: v1_base_headers, params: sign_in_params, as: :json)
      response.parsed_body['data']['token']
    end

    before { reader_user }

    it 'returns a 204 status code' do
      expect { request }.to change(JwtDenyList, :count).by(1)

      expect(response).to have_http_status(:no_content)
      expect(response.body).to be_blank
    end
  end
end
