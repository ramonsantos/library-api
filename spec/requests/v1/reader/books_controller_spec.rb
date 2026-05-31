# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Reader::BooksController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:reader_user) }

  describe 'GET /reader/books' do
    subject(:request) { get(reader_books_path, headers: headers, params: params) }

    let(:params) { {} }
    let(:category) { create(:category) }
    let(:author) { create(:author, name: 'Machado de Assis') }
    let(:default_description) { 'Romance brasileiro.' }
    let(:default_details) { { pages: 256, language: 'pt-BR' } }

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

    context 'when success' do
      context 'when there are no books' do
        let(:expected_data) { [] }
        let(:expected_total_count) { 0 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 0 }
        let(:expected_link_first) { { href: '/reader/books?page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/reader/books?page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        before { subject }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'when there are books' do
        let(:book_1) do
          create(
            :book,
            category: category,
            authors: [author],
            title: 'Dom Casmurro',
            isbn: '9780000000101',
            description: default_description,
            details: default_details
          )
        end

        let(:book_2) do
          create(
            :book,
            category: category,
            authors: [author],
            title: 'Memórias Póstumas',
            isbn: '9780000000102',
            description: default_description,
            details: default_details
          )
        end

        let(:book_3) do
          create(
            :book,
            category: category,
            authors: [author],
            title: 'O Alienista',
            isbn: '9780000000103',
            description: default_description,
            details: default_details
          )
        end

        let(:book_4) do
          create(
            :book,
            category: category,
            authors: [author],
            title: 'Quincas Borba',
            isbn: '9780000000104',
            description: default_description,
            details: default_details
          )
        end

        let(:book_5) do
          create(
            :book,
            category: category,
            authors: [author],
            title: 'A Escrava Isaura',
            isbn: '9780000000105',
            description: default_description,
            details: default_details
          )
        end

        let(:expected_book_1) do
          {
            id: book_1.id,
            type: 'book',
            attributes: {
              title: 'Dom Casmurro',
              isbn: '9780000000101',
              description: default_description,
              details: default_details,
              cover_image_url: nil
            },
            relationships: {
              category: { data: { type: 'category', id: category.id } },
              authors: { data: [{ type: 'author', id: author.id }] }
            }
          }
        end

        let(:expected_book_2) do
          {
            id: book_2.id,
            type: 'book',
            attributes: {
              title: 'Memórias Póstumas',
              isbn: '9780000000102',
              description: default_description,
              details: default_details,
              cover_image_url: nil
            },
            relationships: {
              category: { data: { type: 'category', id: category.id } },
              authors: { data: [{ type: 'author', id: author.id }] }
            }
          }
        end

        let(:expected_book_3) do
          {
            id: book_3.id,
            type: 'book',
            attributes: {
              title: 'O Alienista',
              isbn: '9780000000103',
              description: default_description,
              details: default_details,
              cover_image_url: nil
            },
            relationships: {
              category: { data: { type: 'category', id: category.id } },
              authors: { data: [{ type: 'author', id: author.id }] }
            }
          }
        end

        let(:expected_book_4) do
          {
            id: book_4.id,
            type: 'book',
            attributes: {
              title: 'Quincas Borba',
              isbn: '9780000000104',
              description: default_description,
              details: default_details,
              cover_image_url: nil
            },
            relationships: {
              category: { data: { type: 'category', id: category.id } },
              authors: { data: [{ type: 'author', id: author.id }] }
            }
          }
        end

        let(:expected_book_5) do
          {
            id: book_5.id,
            type: 'book',
            attributes: {
              title: 'A Escrava Isaura',
              isbn: '9780000000105',
              description: default_description,
              details: default_details,
              cover_image_url: nil
            },
            relationships: {
              category: { data: { type: 'category', id: category.id } },
              authors: { data: [{ type: 'author', id: author.id }] }
            }
          }
        end

        before do
          book_1
          book_2
          book_3
          book_4
          book_5

          subject
        end

        context 'without params' do
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 5 }
          let(:expected_link_first) { { href: '/reader/books?page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/books?page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }
          let(:expected_data) { [expected_book_5, expected_book_1, expected_book_2, expected_book_3, expected_book_4] }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with pagination params' do
          let(:params) { { page: { offset: page_offset, limit: 3 } } }

          context 'when first page' do
            let(:page_offset) { 1 }
            let(:expected_data) { [expected_book_5, expected_book_1, expected_book_2] }
            let(:expected_total_count) { 5 }
            let(:expected_total_pages) { 2 }
            let(:expected_current_page_items) { 3 }
            let(:expected_link_first) { { href: '/reader/books?page[offset]=1&page[limit]=3' } }
            let(:expected_link_last) { { href: '/reader/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_next) { { href: '/reader/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_prev) { nil }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end

          context 'when last page' do
            let(:page_offset) { 2 }
            let(:expected_data) { [expected_book_3, expected_book_4] }
            let(:expected_total_count) { 5 }
            let(:expected_total_pages) { 2 }
            let(:expected_current_page_items) { 2 }
            let(:expected_link_first) { { href: '/reader/books?page[offset]=1&page[limit]=3' } }
            let(:expected_link_last) { { href: '/reader/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_next) { nil }
            let(:expected_link_prev) { { href: '/reader/books?page[offset]=1&page[limit]=3' } }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end

          context 'when blank page' do
            let(:page_offset) { 3 }
            let(:expected_data) { [] }
            let(:expected_total_count) { 5 }
            let(:expected_total_pages) { 2 }
            let(:expected_current_page_items) { 0 }
            let(:expected_link_first) { { href: '/reader/books?page[offset]=1&page[limit]=3' } }
            let(:expected_link_last) { { href: '/reader/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_next) { nil }
            let(:expected_link_prev) { { href: '/reader/books?page[offset]=2&page[limit]=3' } }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end
        end

        context 'with filter params' do
          let(:params) { { filter: { title: 'dom' } } }
          let(:expected_data) { [expected_book_1] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_first) { { href: '/reader/books?filter[title]=dom&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/books?filter[title]=dom&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with sort params' do
          let(:params) { { sort: sort_param } }
          let(:sort_param) { '-title,isbn' }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 5 }
          let(:expected_link_first) { { href: '/reader/books?sort=-title,isbn&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/books?sort=-title,isbn&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }
          let(:expected_data) { [expected_book_4, expected_book_3, expected_book_2, expected_book_1, expected_book_5] }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with pagination and filter params' do
          let(:params) { { page: { offset: 2, limit: 2 }, filter: { title: 'mem' } } }
          let(:expected_data) { [] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 0 }
          let(:expected_link_first) { { href: '/reader/books?filter[title]=mem&page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/reader/books?filter[title]=mem&page[offset]=1&page[limit]=2' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { { href: '/reader/books?filter[title]=mem&page[offset]=1&page[limit]=2' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with pagination and sort params' do
          let(:params) { { page: { offset: 2, limit: 2 }, sort: '-title' } }
          let(:expected_data) { [expected_book_2, expected_book_1] }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 3 }
          let(:expected_current_page_items) { 2 }
          let(:expected_link_first) { { href: '/reader/books?sort=-title&page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/reader/books?sort=-title&page[offset]=3&page[limit]=2' } }
          let(:expected_link_next) { { href: '/reader/books?sort=-title&page[offset]=3&page[limit]=2' } }
          let(:expected_link_prev) { { href: '/reader/books?sort=-title&page[offset]=1&page[limit]=2' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with filter and sort params' do
          let(:params) { { filter: { title: 'mem' }, sort: '-title' } }
          let(:expected_data) { [expected_book_2] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_first) { { href: '/reader/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with pagination, filter and sort params' do
          let(:params) { { filter: { title: 'mem' }, page: { offset: 1, limit: 2 }, sort: '-title' } }
          let(:expected_data) { [expected_book_2] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_first) { { href: '/reader/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/reader/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=2' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when using ETag and If-None-Match' do
          let(:params) { { filter: { title: 'mem' }, page: { offset: 1, limit: 2 }, sort: '-title' } }
          let(:etag) { response.headers['ETag'] }
          let(:second_request) { get(reader_books_path, headers: second_request_headers, params: params) }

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

            it 'returns not modified with an empty body' do
              expect(response).to have_http_status(:not_modified)
              expect(response.body).to eq('')
            end
          end

          context 'when the list changes after the client cached ETag' do
            before do
              book_2.update(title: 'Updated Title')
              second_request
            end

            it 'returns ok with a non-empty JSON body' do
              expect(response).to have_http_status(:ok)
              expect(response.body).to be_present
            end
          end
        end
      end
    end

    context 'when error' do
      context 'when "Bad Request" error' do
        let(:params) { { sort: 'category' } }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Invalid sort field',
                detail: "The sort field 'category' is not allowed",
                code: 'invalid_sort_field',
                source: { parameter: 'sort' }
              }
            ]
          }
        end

        before { subject }

        it 'returns a 400 status code' do
          expect(response).to have_http_status(:bad_request)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when Unauthorized error' do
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

      context 'when the reader account is deactivated' do
        let(:expected_body) do
          {
            errors: [
              {
                title: 'Reader deactivated',
                detail: 'This reader account has been deactivated',
                code: 'reader_deactivated',
                source: {}
              }
            ]
          }
        end

        before do
          user.reader.update!(deactivated_at: Time.current)
          subject
        end

        it { expect(response).to be_correct_response(:forbidden, expected_body) }
      end
    end
  end
end
