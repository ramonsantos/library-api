# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::CategoriesController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:admin_user) }

  let(:forbidden_error_body) do
    {
      errors: [
        {
          title: 'Forbidden',
          detail: 'You are not allowed to perform this action',
          code: 'forbidden',
          source: {}
        }
      ]
    }
  end

  describe 'GET /admin/categories' do
    subject(:request) { get(admin_categories_path, headers: headers, params: params) }

    let(:params) { {} }

    let(:expected_metadata) do
      {
        total_count: expected_total_count,
        total_pages: expected_total_pages,
        current_page_items: expected_current_page_items
      }
    end

    let(:expected_body) do
      {
        data: expected_data,
        metadata: expected_metadata,
        links: {
          first: expected_link_first,
          last: expected_link_last,
          next: expected_link_next,
          prev: expected_link_prev
        }
      }
    end

    context 'when there are no categories' do
      let(:expected_data) { [] }
      let(:expected_total_count) { 0 }
      let(:expected_total_pages) { 1 }
      let(:expected_current_page_items) { 0 }
      let(:expected_link_first) { { href: '/admin/categories?page[offset]=1&page[limit]=20' } }
      let(:expected_link_last) { { href: '/admin/categories?page[offset]=1&page[limit]=20' } }
      let(:expected_link_next) { nil }
      let(:expected_link_prev) { nil }

      before { subject }

      it do
        expect(response).to be_correct_response(:ok, expected_body)
        expect(response.headers['ETag']).to be_present
      end
    end

    context 'when there are categories' do
      let(:history_category) { create(:category) }
      let(:english_category) { create(:english_category) }
      let(:spanish_category) { create(:spanish_category) }
      let(:russian_category) { create(:russian_category) }
      let(:geography_category) { create(:geography_category) }

      let(:expected_geography_category) do
        { id: geography_category.id, type: 'category', attributes: { name: 'Geografia', code: 'geografia' } }
      end

      let(:expected_history_category) do
        { id: history_category.id, type: 'category', attributes: { name: 'História', code: 'historia' } }
      end

      let(:expected_spanish_category) do
        { id: spanish_category.id, type: 'category', attributes: { name: 'Lingua Espanhola', code: 'lingua_espanhola' } }
      end

      let(:expected_english_category) do
        { id: english_category.id, type: 'category', attributes: { name: 'Lingua Inglesa', code: 'lingua_inglesa' } }
      end

      let(:expected_russian_category) do
        { id: russian_category.id, type: 'category', attributes: { name: 'Lingua Russa', code: 'lingua_russa' } }
      end

      before do
        history_category
        english_category
        spanish_category
        russian_category
        geography_category

        subject
      end

      context 'without params' do
        let(:expected_total_count) { 5 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 5 }
        let(:expected_link_first) { { href: '/admin/categories?page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/admin/categories?page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        let(:expected_data) do
          [
            expected_geography_category,
            expected_history_category,
            expected_spanish_category,
            expected_english_category,
            expected_russian_category
          ]
        end

        it do
          expect(response).to be_correct_response(:ok, expected_body)
          expect(response.headers['ETag']).to be_present
        end
      end

      context 'with pagination params' do
        let(:params) { { page: { offset: page_offset, limit: 3 } } }

        context 'when first page' do
          let(:page_offset) { 1 }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 2 }
          let(:expected_current_page_items) { 3 }
          let(:expected_link_first) { { href: '/admin/categories?page[offset]=1&page[limit]=3' } }
          let(:expected_link_last) { { href: '/admin/categories?page[offset]=2&page[limit]=3' } }
          let(:expected_link_next) { { href: '/admin/categories?page[offset]=2&page[limit]=3' } }
          let(:expected_link_prev) { nil }

          let(:expected_data) do
            [
              expected_geography_category,
              expected_history_category,
              expected_spanish_category
            ]
          end

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when last page' do
          let(:page_offset) { 2 }
          let(:expected_data) { [expected_english_category, expected_russian_category] }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 2 }
          let(:expected_current_page_items) { 2 }
          let(:expected_link_first) { { href: '/admin/categories?page[offset]=1&page[limit]=3' } }
          let(:expected_link_last) { { href: '/admin/categories?page[offset]=2&page[limit]=3' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { { href: '/admin/categories?page[offset]=1&page[limit]=3' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when blank page' do
          let(:page_offset) { 3 }
          let(:expected_data) { [] }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 2 }
          let(:expected_current_page_items) { 0 }
          let(:expected_link_first) { { href: '/admin/categories?page[offset]=1&page[limit]=3' } }
          let(:expected_link_last) { { href: '/admin/categories?page[offset]=2&page[limit]=3' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { { href: '/admin/categories?page[offset]=2&page[limit]=3' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end
      end

      context 'with filtering params' do
        let(:params) { { filter: { name: 'hist' } } }
        let(:expected_data) { [expected_history_category] }
        let(:expected_total_count) { 1 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 1 }
        let(:expected_link_first) { { href: '/admin/categories?filter[name]=hist&page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/admin/categories?filter[name]=hist&page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with sorting params' do
        let(:params) { { sort: sort_param } }

        context 'when descending by name' do
          let(:sort_param) { '-name' }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 5 }
          let(:expected_link_first) { { href: '/admin/categories?sort=-name&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/categories?sort=-name&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          let(:expected_data) do
            [
              expected_russian_category,
              expected_english_category,
              expected_spanish_category,
              expected_history_category,
              expected_geography_category
            ]
          end

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when ascending by name' do
          let(:sort_param) { 'name' }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 5 }
          let(:expected_link_first) { { href: '/admin/categories?sort=name&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/categories?sort=name&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          let(:expected_data) do
            [
              expected_geography_category,
              expected_history_category,
              expected_spanish_category,
              expected_english_category,
              expected_russian_category
            ]
          end

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end
      end

      context 'with pagination and filtering params' do
        let(:params) { { page: { offset: 2, limit: 2 }, filter: { name: 'ling' } } }
        let(:expected_data) { [expected_russian_category] }
        let(:expected_total_count) { 3 }
        let(:expected_total_pages) { 2 }
        let(:expected_current_page_items) { 1 }
        let(:expected_link_first) { { href: '/admin/categories?filter[name]=ling&page[offset]=1&page[limit]=2' } }
        let(:expected_link_last) { { href: '/admin/categories?filter[name]=ling&page[offset]=2&page[limit]=2' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { { href: '/admin/categories?filter[name]=ling&page[offset]=1&page[limit]=2' } }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with pagination and sorting params' do
        let(:params) { { page: { offset: 2, limit: 2 }, sort: '-name' } }
        let(:expected_data) { [expected_spanish_category, expected_history_category] }
        let(:expected_total_count) { 5 }
        let(:expected_total_pages) { 3 }
        let(:expected_current_page_items) { 2 }
        let(:expected_link_first) { { href: '/admin/categories?sort=-name&page[offset]=1&page[limit]=2' } }
        let(:expected_link_last) { { href: '/admin/categories?sort=-name&page[offset]=3&page[limit]=2' } }
        let(:expected_link_next) { { href: '/admin/categories?sort=-name&page[offset]=3&page[limit]=2' } }
        let(:expected_link_prev) { { href: '/admin/categories?sort=-name&page[offset]=1&page[limit]=2' } }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with filtering and sorting params' do
        let(:params) { { filter: { name: 'ling' }, sort: '-name' } }
        let(:expected_total_count) { 3 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 3 }
        let(:expected_link_first) { { href: '/admin/categories?filter[name]=ling&sort=-name&page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/admin/categories?filter[name]=ling&sort=-name&page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        let(:expected_data) do
          [
            expected_russian_category,
            expected_english_category,
            expected_spanish_category
          ]
        end

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with pagination, filtering and sorting params' do
        let(:params) { { filter: { name: 'ling' }, page: { offset: 2, limit: 2 }, sort: '-name' } }
        let(:expected_data) { [expected_spanish_category] }
        let(:expected_total_count) { 3 }
        let(:expected_total_pages) { 2 }
        let(:expected_current_page_items) { 1 }
        let(:expected_link_first) { { href: '/admin/categories?filter[name]=ling&sort=-name&page[offset]=1&page[limit]=2' } }
        let(:expected_link_last) { { href: '/admin/categories?filter[name]=ling&sort=-name&page[offset]=2&page[limit]=2' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { { href: '/admin/categories?filter[name]=ling&sort=-name&page[offset]=1&page[limit]=2' } }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'when using ETag and If-None-Match' do
        let(:params) { { filter: { name: 'ling' }, page: { offset: 2, limit: 2 }, sort: '-name' } }
        let(:etag) { response.headers['ETag'] }
        let(:second_request) { get(admin_categories_path, headers: second_request_headers, params: params) }

        let(:second_request_headers) do
          headers_authorization(
            {
              'Content-Type' => 'application/json',
              'X-version' => 'v1',
              'If-None-Match' => etag
            },
            user
          )
        end

        before { etag }

        context 'when If-None-Match matches the current list' do
          before { second_request }

          it do
            expect(response).to have_http_status(:not_modified)
            expect(response.body).to eq('')
          end
        end

        context 'when the list changes after the client cached ETag' do
          before do
            english_category.update(name: 'English Category')
            second_request
          end

          it do
            expect(response).to have_http_status(:ok)
            expect(response.body).to be_present
          end
        end
      end
    end

    context 'when error' do
      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }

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

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end
    end
  end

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

      it do
        expect { request }.to change(Category, :count).from(0).to(1)

        expect(response).to be_correct_response(:created, expected_body)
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

        it { expect(response).to be_correct_response(:bad_request, expected_body) }
      end

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:attributes) { { name: 'História', code: 'historia' } }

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

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }
        let(:attributes) { { name: 'História', code: 'historia' } }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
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

        it { expect(response).to be_correct_response(:conflict, expected_body) }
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

        it do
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

      it do
        expect { request }.to change(fetch_attributes_proc, :call).from(initial_attribute_values).to(updated_attribute_values)

        expect(response).to be_correct_response(:ok, expected_body)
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

        it { expect(response).to be_correct_response(:bad_request, expected_body) }
      end

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:category) { create(:category, name: 'Geografia', code: 'geografia') }
        let(:category_id) { category.id }
        let(:attributes) { { name: 'História do Brasil', code: 'historia_brasil' } }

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

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }
        let(:category) { create(:category, name: 'Geografia', code: 'geografia') }
        let(:category_id) { category.id }
        let(:attributes) { { name: 'História do Brasil', code: 'historia_brasil' } }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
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

        it { expect(response).to be_correct_response(:not_found, expected_body) }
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

        it do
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

        it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
      end
    end
  end

  describe 'DELETE /admin/categories/:id' do
    subject(:request) { delete(admin_category_path(category_id), headers: headers) }

    context 'when success' do
      let!(:category) { create(:geography_category) }
      let(:category_id) { category.id }

      it do
        expect { request }.to change(Category, :count).by(-1)

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
      end
    end

    context 'when error' do
      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let!(:category) { create(:geography_category) }
        let(:category_id) { category.id }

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

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }
        let!(:category) { create(:geography_category) }
        let(:category_id) { category.id }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when category has books' do
        let!(:category) { create(:geography_category) }
        let(:category_id) { category.id }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Deletion not allowed',
                detail: 'This Category cannot be deleted while it has one or more books.',
                code: 'resource_has_dependent_records',
                source: {}
              }
            ]
          }
        end

        before { create(:book, category: category) }

        it do
          expect { request }.not_to change(Category, :count)

          expect(response).to be_correct_response(:unprocessable_content, expected_body)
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

        it { expect(response).to be_correct_response(:not_found, expected_body) }
      end
    end
  end
end
