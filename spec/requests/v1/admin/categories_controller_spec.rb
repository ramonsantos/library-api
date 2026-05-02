# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::CategoriesController, type: :request do
  let(:headers) { v1_base_headers }

  let(:params) do
    {
      data: {
        type: 'category',
        attributes: attributes
      }
    }
  end

  describe 'POST /admin/categories' do
    subject(:request) { post(admin_categories_path, headers: headers, params: params.to_json) }

    context 'when success' do
      let(:attributes) { { name: 'História', code: 'historia' } }

      let(:expected_body) do
        {
          data: {
            id: Category.pick(:id),
            type: 'category',
            attributes: { name: 'História', code: 'historia' }
          }
        }
      end

      it 'creates a new category' do
        expect { request }.to change(Category, :count).from(0).to(1)

        expect(response).to have_http_status(:created)
        expect(parsed_response).to eq(expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Bad Request" error' do
        let(:params) { { name: 'História', code: 'historia' } }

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

      context 'when "Conflict" error' do
        let(:attributes) { { name: 'História do Brasil', code: 'historia' } }

        let(:error_message) do
          <<~ERROR_MESSAGE
            PG::UniqueViolation: ERROR:  duplicate key value violates unique constraint "index_categories_on_code
            DETAIL:  Key (code)=(historia) already exists.
          ERROR_MESSAGE
        end

        let(:expected_errors) do
          [
            {
              title: 'Resource already exists',
              detail: 'This Category already exists',
              code: 'resource_already_exists',
              source: {}
            }
          ]
        end

        before do
          create(:category)
          allow(Category).to receive(:create!).and_raise(ActiveRecord::RecordNotUnique.new(error_message))

          subject
        end

        it 'returns a 409 status code' do
          expect(response).to have_http_status(:conflict)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when "Unprocessable Content" error' do
        let(:attributes) { { name: '', code: 'historia' } }

        let(:expected_errors) do
          [
            {
              title: 'Resource already exists',
              detail: 'The Category already exists',
              code: 'resource_already_exists',
              source: { pointer: '/data/attributes/code' }
            },
            {
              title: 'Attribute is required',
              detail: "The attribute 'name' can't be blank",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes/name' }
            }
          ]
        end

        before do
          create(:category)
          subject
        end

        it 'returns a 422 status code' do
          expect(response).to have_http_status(:unprocessable_content)
          expect(parsed_response).to eq(expected_body)
        end
      end
    end
  end
end
