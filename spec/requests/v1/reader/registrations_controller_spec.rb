# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Reader::RegistrationsController, type: :request do
  let(:headers) { v1_base_headers }
  let(:entity_type) { 'reader_user' }

  let(:request_body) do
    {
      data: {
        type: entity_type,
        attributes: attributes
      }
    }
  end

  describe 'POST /v1/reader/sign_up' do
    subject(:request) { post(reader_sign_up_path, headers: headers, params: request_body.to_json) }

    let(:attributes) { { email: 'user.test@gmail.com', password: '123456' } }

    context 'when success' do
      let(:expected_body) do
        {
          data: {
            type: 'reader',
            attributes: {
              email: 'user.test@gmail.com'
            }
          },
          meta: {
            info: 'User created with success.'
          }
        }
      end

      it 'return success' do
        expect { request }.to change(ReaderUser, :count).by(1)

        expect(response).to have_http_status(:created)
        expect(parsed_response).to eq(expected_body)
      end
    end

    context 'when error' do
      context 'when BadRequest error' do
        let(:attributes) { { password: '123456' } }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Attribute is required',
                detail: "The attribute 'email' can't be blank",
                code: 'attribute_blank',
                source: { pointer: '/data/attributes/email' }
              }
            ]
          }
        end

        it 'return error' do
          expect { request }.not_to change(ReaderUser, :count)

          expect(response).to have_http_status(:bad_request)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when Conflict error' do
        let(:expected_body) do
          {
            errors: [
              {
                title: 'Resource already exists',
                detail: 'This ReaderUser already exists',
                code: 'resource_already_exists',
                source: {}
              }
            ]
          }
        end

        before { create(:reader_user) }

        it 'return error' do
          expect { request }.not_to change(ReaderUser, :count)

          expect(response).to have_http_status(:conflict)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when UnprocessableEntity error' do
        context 'when password is too short' do
          let(:attributes) { { email: 'user.test@gmail.com', password: '12345' } }

          let(:expected_body) do
            {
              errors: [
                {
                  title: 'Attribute too short',
                  detail: "The attribute 'password' is too short (minimum is 6 characters)",
                  code: 'attribute_too_short',
                  source: {
                    pointer: '/data/attributes/password'
                  }
                }
              ]
            }
          end

          it 'return error' do
            expect { request }.not_to change(ReaderUser, :count)

            expect(response).to have_http_status(:unprocessable_content)
            expect(parsed_response).to eq(expected_body)
          end
        end
      end
    end
  end
end
