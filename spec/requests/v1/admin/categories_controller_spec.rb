# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::CategoriesController, type: :request do
  let(:headers) { v1_base_headers }

  describe 'POST /admin/categories' do
    subject(:request) { post(admin_categories_path, headers: headers, params: params.to_json) }

    let(:params) do
      {
        data: {
          type: 'category',
          attributes: attributes
        }
      }
    end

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
        let(:attributes) { { name: '', code: 'historia' } }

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
          expect(parsed_response[:errors]).to match_array(expected_errors)
        end
      end
    end
  end

  describe 'PATCH /admin/categories/:id' do
    subject(:request) { patch(admin_category_path(category_id), headers: headers, params: params.to_json) }

    let(:params) do
      {
        data: {
          id: category_id,
          type: 'category',
          attributes: attributes
        }
      }
    end

    context 'when success' do
      let(:category) { create(:category, name: 'Geografia', code: 'geografia') }
      let(:category_id) { category.id }
      let(:attributes) { { name: 'História do Brasil', code: 'historia_brasil' } }
      let(:initial_attribute_values) { ['Geografia', 'geografia'] }
      let(:updated_attribute_values) { ['História do Brasil', 'historia_brasil'] }

      let(:fetch_attributes_proc) do
        proc { Category.where(id: category_id).pick(:name, :code) }
      end

      let(:expected_body) do
        {
          data: {
            id: category_id,
            type: 'category',
            attributes: { name: 'História do Brasil', code: 'historia_brasil' }
          }
        }
      end

      it 'updates the category' do
        expect { request }.to change(fetch_attributes_proc, :call).from(initial_attribute_values).to(updated_attribute_values)

        expect(response).to have_http_status(:ok)
        expect(parsed_response).to eq(expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Bad Request" error' do
        let(:category) { create(:category, name: 'Geografia', code: 'geografia') }
        let(:category_id) { category.id }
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

      context 'when "Not Found" error' do
        let(:category_id) { '00000000-0000-0000-0000-000000000000' }
        let(:attributes) { { name: 'X', code: 'y' } }

        let(:expected_errors) do
          [
            {
              title: 'Resource not found',
              detail: 'The Category with the given id was not found',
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

      context 'when "Conflict" error' do
        let(:category) { create(:category, name: 'Geografia', code: 'geografia') }
        let(:category_id) { category.id }
        let(:attributes) { { name: 'História', code: 'historia' } }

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
          subject
        end

        it 'returns a 409 status code' do
          expect(response).to have_http_status(:conflict)
          expect(parsed_response[:errors]).to match_array(expected_errors)
        end
      end

      context 'when "Unprocessable Content" error' do
        let(:category) { create(:category, name: 'Geografia', code: 'geografia') }
        let(:category_id) { category.id }
        let(:attributes) { { name: '' } }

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
          expect(parsed_response).to eq(expected_body)
        end
      end
    end
  end

  describe 'DELETE /admin/categories/:id' do
    subject(:request) { delete(admin_category_path(category_id), headers: headers) }

    context 'when success' do
      let!(:category) { create(:category, name: 'Geografia', code: 'geografia') }
      let(:category_id) { category.id }

      it 'removes the category' do
        expect { request }.to change(Category, :count).by(-1)

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
      end
    end

    context 'when category does not exist' do
      let(:category_id) { '00000000-0000-0000-0000-000000000000' }

      let(:expected_body) do
        {
          errors: [
            {
              title: 'Resource not found',
              detail: 'The Category with the given id was not found',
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
