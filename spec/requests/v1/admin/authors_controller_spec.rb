# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::AuthorsController, type: :request do
  let(:headers) { v1_base_headers }

  describe 'POST /admin/authors' do
    subject(:request) { post(admin_authors_path, headers: headers, params: params.to_json) }

    let(:params) do
      {
        data: {
          type: 'author',
          attributes: attributes
        }
      }
    end

    context 'when success' do
      let(:attributes) do
        {
          name: 'Maria Silva',
          nationality: 'Brasileira',
          biography: 'Escritora de ficção científica.'
        }
      end

      let(:expected_body) do
        {
          data: {
            id: Author.pick(:id),
            type: 'author',
            attributes: {
              name: 'Maria Silva',
              nationality: 'Brasileira',
              biography: 'Escritora de ficção científica.'
            }
          }
        }
      end

      it 'creates a new author' do
        expect { request }.to change(Author, :count).from(0).to(1)

        expect(response).to have_http_status(:created)
        expect(parsed_response).to eq(expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Bad Request" error' do
        let(:params) { { name: 'Maria Silva' } }

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "The attribute 'data' can't be blank",
              code: 'attribute_blank',
              source: {
                pointer: '/data'
              }
            }
          ]
        end

        before { subject }

        it 'returns a 400 status code' do
          expect(response).to have_http_status(:bad_request)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when "Unprocessable Content" error' do
        let(:attributes) { { name: '', nationality: 'X', biography: 'Y' } }

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "The attribute 'name' can't be blank",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes/name' }
            }
          ]
        end

        before { subject }

        it 'returns a 422 status code' do
          expect(response).to have_http_status(:unprocessable_content)
          expect(parsed_response[:errors]).to eq(expected_errors)
        end
      end
    end
  end
end
