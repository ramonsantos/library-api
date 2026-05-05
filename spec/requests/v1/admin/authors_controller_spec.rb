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

  describe 'PATCH /admin/authors/:id' do
    subject(:request) { patch(admin_author_path(author_id), headers: headers, params: params.to_json) }

    let(:params) do
      {
        data: {
          id: author_id,
          type: 'author',
          attributes: attributes
        }
      }
    end

    context 'when success' do
      let(:author) { create(:author, name: 'Maria Silva', nationality: 'Brasileira', biography: 'Bio inicial.') }
      let(:author_id) { author.id }
      let(:attributes) do
        {
          name: 'Maria Silva Santos',
          nationality: 'Brasil',
          biography: 'Bio atualizada.'
        }
      end
      let(:initial_attribute_values) { ['Maria Silva', 'Brasileira', 'Bio inicial.'] }
      let(:updated_attribute_values) { ['Maria Silva Santos', 'Brasil', 'Bio atualizada.'] }

      let(:fetch_attributes_proc) do
        proc { Author.where(id: author_id).pick(:name, :nationality, :biography) }
      end

      let(:expected_body) do
        {
          data: {
            id: author_id,
            type: 'author',
            attributes: {
              name: 'Maria Silva Santos',
              nationality: 'Brasil',
              biography: 'Bio atualizada.'
            }
          }
        }
      end

      it 'updates the author' do
        expect { request }.to change(fetch_attributes_proc, :call).from(initial_attribute_values).to(updated_attribute_values)

        expect(response).to have_http_status(:ok)
        expect(parsed_response).to eq(expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Bad Request" error' do
        let(:author) { create(:author) }
        let(:author_id) { author.id }
        let(:params) { { name: 'X' } }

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

      context 'when "Not Found" error' do
        let(:author_id) { '00000000-0000-0000-0000-000000000000' }
        let(:attributes) { { name: 'X', nationality: 'Y', biography: 'Z' } }

        let(:expected_errors) do
          [
            {
              title: 'Resource not found',
              detail: 'The Author with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        end

        before { subject }

        it 'returns a 404 status code' do
          expect(response).to have_http_status(:not_found)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when "Unprocessable Content" error' do
        let(:author) { create(:author) }
        let(:author_id) { author.id }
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

  describe 'DELETE /admin/authors/:id' do
    subject(:request) { delete(admin_author_path(author_id), headers: headers) }

    context 'when success' do
      let!(:author) { create(:author) }
      let(:author_id) { author.id }

      it 'removes the author' do
        expect { request }.to change(Author, :count).by(-1)

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
      end
    end

    context 'when author does not exist' do
      let(:author_id) { '00000000-0000-0000-0000-000000000000' }

      let(:expected_body) do
        {
          errors: [
            {
              title: 'Resource not found',
              detail: 'The Author with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        }
      end

      before { subject }

      it 'returns a 404 status code' do
        expect(response).to have_http_status(:not_found)
        expect(parsed_response).to eq(expected_body)
      end
    end
  end
end
