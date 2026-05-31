# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::BooksController, type: :request do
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

  describe 'GET /admin/books' do
    subject(:request) { get(admin_books_path, headers: headers, params: params) }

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
        let(:expected_link_first) { { href: '/admin/books?page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/admin/books?page[offset]=1&page[limit]=20' } }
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
          let(:expected_link_first) { { href: '/admin/books?page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/books?page[offset]=1&page[limit]=20' } }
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
            let(:expected_link_first) { { href: '/admin/books?page[offset]=1&page[limit]=3' } }
            let(:expected_link_last) { { href: '/admin/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_next) { { href: '/admin/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_prev) { nil }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end

          context 'when last page' do
            let(:page_offset) { 2 }
            let(:expected_data) { [expected_book_3, expected_book_4] }
            let(:expected_total_count) { 5 }
            let(:expected_total_pages) { 2 }
            let(:expected_current_page_items) { 2 }
            let(:expected_link_first) { { href: '/admin/books?page[offset]=1&page[limit]=3' } }
            let(:expected_link_last) { { href: '/admin/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_next) { nil }
            let(:expected_link_prev) { { href: '/admin/books?page[offset]=1&page[limit]=3' } }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end

          context 'when blank page' do
            let(:page_offset) { 3 }
            let(:expected_data) { [] }
            let(:expected_total_count) { 5 }
            let(:expected_total_pages) { 2 }
            let(:expected_current_page_items) { 0 }
            let(:expected_link_first) { { href: '/admin/books?page[offset]=1&page[limit]=3' } }
            let(:expected_link_last) { { href: '/admin/books?page[offset]=2&page[limit]=3' } }
            let(:expected_link_next) { nil }
            let(:expected_link_prev) { { href: '/admin/books?page[offset]=2&page[limit]=3' } }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end
        end

        context 'with filter params' do
          let(:params) { { filter: { title: 'dom' } } }
          let(:expected_data) { [expected_book_1] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_first) { { href: '/admin/books?filter[title]=dom&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/books?filter[title]=dom&page[offset]=1&page[limit]=20' } }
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
          let(:expected_link_first) { { href: '/admin/books?sort=-title,isbn&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/books?sort=-title,isbn&page[offset]=1&page[limit]=20' } }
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
          let(:expected_link_first) { { href: '/admin/books?filter[title]=mem&page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/admin/books?filter[title]=mem&page[offset]=1&page[limit]=2' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { { href: '/admin/books?filter[title]=mem&page[offset]=1&page[limit]=2' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with pagination and sort params' do
          let(:params) { { page: { offset: 2, limit: 2 }, sort: '-title' } }
          let(:expected_data) { [expected_book_2, expected_book_1] }
          let(:expected_total_count) { 5 }
          let(:expected_total_pages) { 3 }
          let(:expected_current_page_items) { 2 }
          let(:expected_link_first) { { href: '/admin/books?sort=-title&page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/admin/books?sort=-title&page[offset]=3&page[limit]=2' } }
          let(:expected_link_next) { { href: '/admin/books?sort=-title&page[offset]=3&page[limit]=2' } }
          let(:expected_link_prev) { { href: '/admin/books?sort=-title&page[offset]=1&page[limit]=2' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with filter and sort params' do
          let(:params) { { filter: { title: 'mem' }, sort: '-title' } }
          let(:expected_data) { [expected_book_2] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_first) { { href: '/admin/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=20' } }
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
          let(:expected_link_first) { { href: '/admin/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/admin/books?filter[title]=mem&sort=-title&page[offset]=1&page[limit]=2' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when using ETag and If-None-Match' do
          let(:params) { { filter: { title: 'mem' }, page: { offset: 1, limit: 2 }, sort: '-title' } }
          let(:etag) { response.headers['ETag'] }
          let(:second_request) { get(admin_books_path, headers: second_request_headers, params: params) }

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

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :without_roles) }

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

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end
    end
  end

  describe 'POST /admin/books' do
    subject(:request) { post(admin_books_path, headers: headers, params: params.to_json) }

    let(:category) { create(:category) }
    let(:author_1) { create(:author, name: 'Maria Silva') }
    let(:author_2) { create(:author, name: 'João Santos') }

    let(:params) do
      {
        data: {
          type: 'book',
          attributes: attributes,
          relationships: relationships
        }
      }
    end

    let(:attributes) do
      {
        title: 'O Alienista',
        isbn: '9780000000003',
        description: nil,
        details: { 'pages' => 256 }
      }
    end

    let(:relationships) do
      {
        category: {
          data: {
            type: 'category',
            id: category.id
          }
        },
        authors: {
          data: [
            {
              type: 'author',
              id: author_1.id
            },
            {
              type: 'author',
              id: author_2.id
            }
          ]
        }
      }
    end

    context 'when success' do
      let(:expected_body) do
        {
          data: {
            id: Book.pick(:id),
            type: 'book',
            attributes: {
              title: 'O Alienista',
              isbn: '9780000000003',
              description: nil,
              details: { pages: 256 },
              cover_image_url: nil
            },
            relationships: {
              category: {
                data: {
                  type: 'category',
                  id: category.id
                }
              },
              authors: {
                data: [
                  {
                    type: 'author',
                    id: author_1.id
                  },
                  {
                    type: 'author',
                    id: author_2.id
                  }
                ]
              }
            }
          }
        }
      end

      it do
        expect { request }.to change(Book, :count).from(0).to(1)

        expect(response).to be_correct_response(:created, expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Bad Request" error' do
        context 'when the root data object is missing' do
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

          it { expect(response).to be_correct_response(:bad_request, expected_body) }
        end

        context 'when the relationships block is missing' do
          let(:params) do
            {
              data: {
                type: 'book',
                attributes: attributes
              }
            }
          end

          let(:expected_errors) do
            [
              {
                title: 'Attribute is required',
                detail: "The attribute 'relationships' can't be blank",
                code: 'attribute_blank',
                source: {
                  pointer: '/data/relationships'
                }
              }
            ]
          end

          before { subject }

          it { expect(response).to be_correct_response(:bad_request, expected_body) }
        end
      end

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

      context 'when "Not Found" error' do
        context 'when the category id does not exist' do
          let(:relationships) do
            {
              category: {
                data: { type: 'category', id: '00000000-0000-0000-0000-000000000000' }
              }
            }
          end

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

        context 'when an author id does not exist' do
          let(:relationships) do
            {
              category: {
                data: { type: 'category', id: category.id }
              },
              authors: {
                data: [{ type: 'author', id: '00000000-0000-0000-0000-000000000000' }]
              }
            }
          end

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

          it { expect(response).to be_correct_response(:not_found, expected_body) }
        end
      end

      context 'when "Conflict" error' do
        let(:expected_errors) do
          [
            {
              title: 'Resource already exists',
              detail: 'This Book already exists',
              code: 'resource_already_exists',
              source: {}
            }
          ]
        end

        before do
          create(:book, category: category, isbn: '9780000000004')
          subject
        end

        context 'when the isbn is already taken' do
          let(:attributes) do
            {
              title: 'Outro título',
              isbn: '9780000000004',
              description: nil,
              details: {}
            }
          end

          it { expect(response).to be_correct_response(:conflict, expected_body) }
        end
      end

      context 'when "Unprocessable Content" error' do
        context 'when required attributes are blank' do
          let(:expected_errors) do
            [
              {
                title: 'Attribute is required',
                detail: "The attribute 'title' can't be blank",
                code: 'attribute_blank',
                source: { pointer: '/data/attributes/title' }
              },
              {
                title: 'Attribute is required',
                detail: "The attribute 'isbn' can't be blank",
                code: 'attribute_blank',
                source: { pointer: '/data/attributes/isbn' }
              }
            ]
          end

          let(:attributes) do
            {
              title: '',
              isbn: nil,
              description: nil,
              details: {}
            }
          end

          before { subject }

          it 'returns a 422 status code' do
            expect(response).to have_http_status(:unprocessable_content)
            expect(parsed_response[:errors]).to eq(expected_errors)
          end
        end

        context 'when the authors list is empty' do
          let(:relationships) do
            {
              category: {
                data: {
                  type: 'category',
                  id: category.id
                }
              },
              authors: {
                data: []
              }
            }
          end

          let(:expected_errors) do
            [
              {
                title: 'Attribute is required',
                detail: "The attribute 'authors' can't be blank",
                code: 'attribute_blank',
                source: { pointer: '/data/attributes/authors' }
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

  describe 'GET /admin/books/:id' do
    subject(:request) { get(admin_book_path(book_id), headers: headers) }

    let(:category) { create(:category) }
    let(:author_1) { create(:author, name: 'Maria Silva') }
    let(:book_id) { book_record.id }

    let(:book_record) do
      create(
        :book,
        category: category,
        title: 'Dom Casmurro',
        description: 'Romance brasileiro.',
        details: { 'pages' => 256 },
        isbn: '9780000000500',
        authors: [author_1]
      ).tap do |book|
        book.cover_image.attach(
          io: Rails.root.join('spec/fixtures/files/test_cover.png').open,
          filename: 'cover.png',
          content_type: 'image/png'
        )
        book.save!
      end
    end

    context 'when success' do
      let(:expected_cover_url) do
        Rails.application.routes.url_helpers.rails_blob_url(book_record.reload.cover_image, only_path: false)
      end

      let(:expected_body) do
        {
          data: {
            id: book_id,
            type: 'book',
            attributes: {
              title: 'Dom Casmurro',
              isbn: '9780000000500',
              description: 'Romance brasileiro.',
              details: { pages: 256 },
              cover_image_url: expected_cover_url
            },
            relationships: {
              category: {
                data: {
                  type: 'category',
                  id: category.id
                }
              },
              authors: {
                data: [
                  {
                    type: 'author',
                    id: author_1.id
                  }
                ]
              }
            }
          }
        }
      end

      before do
        book_record
        request
      end

      it { expect(response).to be_correct_response(:ok, expected_body) }
    end

    context 'when error' do
      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:book_id) { book_record.id }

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
          book_record
          subject
        end

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }

        before do
          book_record
          subject
        end

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when book does not exist' do
        let(:book_id) { '00000000-0000-0000-0000-000000000000' }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Resource not found',
                detail: 'The Book with the given id was not found',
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

  describe 'PATCH /admin/books/:id' do
    subject(:request) { patch(admin_book_path(book_id), headers: headers, params: params.to_json) }

    let(:category) { create(:category) }
    let(:author_1) { create(:author, name: 'Maria Silva') }
    let(:initial_title) { 'Dom Casmurro' }
    let(:initial_description) { 'Romance brasileiro.' }
    let(:initial_details) { { 'pages' => 256, 'language' => 'pt-BR' } }
    let(:book_id) { book_record.id }

    let(:book_record) do
      create(
        :book,
        category: category,
        title: initial_title,
        description: initial_description,
        details: initial_details,
        isbn: '9780000000500',
        authors: [author_1]
      )
    end

    let(:params) do
      {
        data: {
          id: book_id,
          type: 'book',
          attributes: attributes
        }
      }
    end

    context 'when success' do
      let(:updated_title) { 'Memórias Póstumas' }
      let(:updated_description) { 'Obra de Machado de Assis.' }
      let(:updated_details) { { 'pages' => 320, 'edition' => 2 } }

      let(:attributes) do
        {
          title: updated_title,
          description: updated_description,
          details: updated_details
        }
      end

      let(:initial_values) do
        [initial_title, initial_description, initial_details]
      end

      let(:updated_values) do
        [updated_title, updated_description, updated_details]
      end

      let(:fetch_attributes_proc) do
        proc do
          title, description, details = Book.where(id: book_id).pick(:title, :description, :details)
          [title, description, details]
        end
      end

      let(:expected_body) do
        {
          data: {
            id: book_id,
            type: 'book',
            attributes: {
              title: updated_title,
              isbn: '9780000000500',
              description: updated_description,
              details: updated_details.deep_symbolize_keys,
              cover_image_url: nil
            },
            relationships: {
              category: {
                data: {
                  type: 'category',
                  id: category.id
                }
              },
              authors: {
                data: [
                  {
                    type: 'author',
                    id: author_1.id
                  }
                ]
              }
            }
          }
        }
      end

      before { book_record }

      it do
        expect { request }.to change(fetch_attributes_proc, :call).from(initial_values).to(updated_values)

        expect(response).to be_correct_response(:ok, expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      before { subject }

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }

        let(:attributes) do
          {
            title: 'Memórias Póstumas',
            description: 'Obra de Machado de Assis.',
            details: { 'pages' => 320, 'edition' => 2 }
          }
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

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }

        let(:attributes) do
          {
            title: 'Memórias Póstumas',
            description: 'Obra de Machado de Assis.',
            details: { 'pages' => 320, 'edition' => 2 }
          }
        end

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when "Bad Request" error' do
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

        it { expect(response).to be_correct_response(:bad_request, expected_body) }
      end

      context 'when "Not Found" error' do
        let(:book_id) { '00000000-0000-0000-0000-000000000000' }
        let(:attributes) { { title: 'X' } }

        let(:expected_errors) do
          [
            {
              title: 'Resource not found',
              detail: 'The Book with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        end

        it { expect(response).to be_correct_response(:not_found, expected_body) }
      end

      context 'when "Unprocessable Content" error' do
        let(:attributes) { { title: '', description: 'x' } }

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "The attribute 'title' can't be blank",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes/title' }
            }
          ]
        end

        it do
          expect(response).to have_http_status(:unprocessable_content)
          expect(parsed_response[:errors]).to eq(expected_errors)
        end
      end
    end
  end

  describe 'DELETE /admin/books/:id' do
    subject(:request) { delete(admin_book_path(book_id), headers: headers) }

    let!(:book_record) { create(:book) }

    context 'when success' do
      let(:book_id) { book_record.id }

      it do
        expect { request }.to change(Book, :count).by(-1).and(
          change(BookAuthor, :count).by(-1)
        )

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
      end
    end

    context 'when error' do
      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:book_id) { book_record.id }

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
        let(:book_id) { book_record.id }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when book does not exist' do
        let(:book_id) { '00000000-0000-0000-0000-000000000000' }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Resource not found',
                detail: 'The Book with the given id was not found',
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
