# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::AuthorsController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:admin_user) }

  describe 'GET /admin/authors' do
    subject(:request) { get(admin_authors_path, headers: headers, params: params) }

    let(:params) { {} }

    let(:default_nationality) { 'Brasileira' }
    let(:default_biography) { 'Nascida em 1990, Maria Silva é uma escritora brasileira de história.' }

    let(:expected_body) do
      {
        data: expected_data,
        metadata: {
          total_count: expected_total_count,
          total_pages: expected_total_pages,
          current_page_items: expected_current_page_items
        },
        links: {
          first: expected_link_first,
          last: expected_link_last,
          next: expected_link_next,
          prev: expected_link_prev
        }
      }
    end

    context 'when there are no authors' do
      let(:expected_data) { [] }
      let(:expected_total_count) { 0 }
      let(:expected_total_pages) { 1 }
      let(:expected_current_page_items) { 0 }
      let(:expected_link_first) { { href: '/admin/authors?page[offset]=1&page[limit]=20' } }
      let(:expected_link_last) { { href: '/admin/authors?page[offset]=1&page[limit]=20' } }
      let(:expected_link_next) { nil }
      let(:expected_link_prev) { nil }

      before { subject }

      it 'returns an empty list with metadata and links' do
        expect(response).to have_http_status(:ok)
        expect(parsed_response).to eq(expected_body)
        expect(response.headers['ETag']).to be_present
      end
    end

    context 'when there are authors' do
      let(:author_1) { create(:author, name: 'Hugo Alencar') }
      let(:author_2) { create(:author, name: 'Luciana Ferreira') }
      let(:author_3) { create(:author, name: 'Luciana Andrade') }
      let(:author_4) { create(:author, name: 'Luciana Santos') }
      let(:author_5) { create(:author, name: 'Gabriel Souza') }

      before do
        author_1
        author_2
        author_3
        author_4
        author_5

        subject
      end

      context 'without params' do
        let(:expected_body) do
          {
            data: [
              {
                id: author_5.id,
                type: 'author',
                attributes: { name: 'Gabriel Souza', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_1.id,
                type: 'author',
                attributes: { name: 'Hugo Alencar', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_3.id,
                type: 'author',
                attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_2.id,
                type: 'author',
                attributes: { name: 'Luciana Ferreira', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_4.id,
                type: 'author',
                attributes: { name: 'Luciana Santos', nationality: default_nationality, biography: default_biography }
              }
            ],
            metadata: { total_count: 5, total_pages: 1, current_page_items: 5 },
            links: {
              first: { href: '/admin/authors?page[offset]=1&page[limit]=20' },
              last: { href: '/admin/authors?page[offset]=1&page[limit]=20' },
              next: nil,
              prev: nil
            }
          }
        end

        it 'returns the authors with metadata and links' do
          expect(response).to have_http_status(:ok)
          expect(parsed_response).to eq(expected_body)
          expect(response.headers['ETag']).to be_present
        end
      end

      context 'with pagination params' do
        let(:params) { { page: { offset: page_offset, limit: 3 } } }

        context 'when first page' do
          let(:page_offset) { 1 }

          let(:expected_body) do
            {
              data: [
                {
                  id: author_5.id,
                  type: 'author',
                  attributes: { name: 'Gabriel Souza', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_1.id,
                  type: 'author',
                  attributes: { name: 'Hugo Alencar', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_3.id,
                  type: 'author',
                  attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
                }
              ],
              metadata: { total_count: 5, total_pages: 2, current_page_items: 3 },
              links: {
                first: { href: '/admin/authors?page[offset]=1&page[limit]=3' },
                last: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
                next: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
                prev: nil
              }
            }
          end

          it 'returns the authors with metadata and links' do
            expect(response).to have_http_status(:ok)
            expect(parsed_response).to eq(expected_body)
          end
        end

        context 'when last page' do
          let(:page_offset) { 2 }

          let(:expected_body) do
            {
              data: [
                {
                  id: author_2.id,
                  type: 'author',
                  attributes: { name: 'Luciana Ferreira', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_4.id,
                  type: 'author',
                  attributes: { name: 'Luciana Santos', nationality: default_nationality, biography: default_biography }
                }
              ],
              metadata: { total_count: 5, total_pages: 2, current_page_items: 2 },
              links: {
                first: { href: '/admin/authors?page[offset]=1&page[limit]=3' },
                last: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
                next: nil,
                prev: { href: '/admin/authors?page[offset]=1&page[limit]=3' }
              }
            }
          end

          it 'returns the remaining authors with metadata and links' do
            expect(response).to have_http_status(:ok)
            expect(parsed_response).to eq(expected_body)
          end
        end

        context 'when blank page' do
          let(:page_offset) { 3 }

          let(:expected_body) do
            {
              data: [],
              metadata: { total_count: 5, total_pages: 2, current_page_items: 0 },
              links: {
                first: { href: '/admin/authors?page[offset]=1&page[limit]=3' },
                last: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
                next: nil,
                prev: { href: '/admin/authors?page[offset]=2&page[limit]=3' }
              }
            }
          end

          it 'returns an empty data array and pagination metadata for an out-of-range page' do
            expect(response).to have_http_status(:ok)
            expect(parsed_response).to eq(expected_body)
          end
        end
      end

      context 'with filtering params' do
        let(:params) { { filter: { name: 'hug' } } }

        let(:expected_body) do
          {
            data: [
              {
                id: author_1.id,
                type: 'author',
                attributes: { name: 'Hugo Alencar', nationality: default_nationality, biography: default_biography }
              }
            ],
            metadata: { total_count: 1, total_pages: 1, current_page_items: 1 },
            links: {
              first: { href: '/admin/authors?filter[name]=hug&page[offset]=1&page[limit]=20' },
              last: { href: '/admin/authors?filter[name]=hug&page[offset]=1&page[limit]=20' },
              next: nil,
              prev: nil
            }
          }
        end

        it 'returns only authors matching the name prefix with metadata and links' do
          expect(response).to have_http_status(:ok)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'with sorting params' do
        let(:params) { { sort: sort_param } }

        context 'when descending by name' do
          let(:sort_param) { '-name' }

          let(:expected_body) do
            {
              data: [
                {
                  id: author_4.id,
                  type: 'author',
                  attributes: { name: 'Luciana Santos', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_2.id,
                  type: 'author',
                  attributes: { name: 'Luciana Ferreira', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_3.id,
                  type: 'author',
                  attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_1.id,
                  type: 'author',
                  attributes: { name: 'Hugo Alencar', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_5.id,
                  type: 'author',
                  attributes: { name: 'Gabriel Souza', nationality: default_nationality, biography: default_biography }
                }
              ],
              metadata: { total_count: 5, total_pages: 1, current_page_items: 5 },
              links: {
                first: { href: '/admin/authors?sort=-name&page[offset]=1&page[limit]=20' },
                last: { href: '/admin/authors?sort=-name&page[offset]=1&page[limit]=20' },
                next: nil,
                prev: nil
              }
            }
          end

          it 'returns authors ordered by name descending with metadata and links' do
            expect(response).to have_http_status(:ok)
            expect(parsed_response).to eq(expected_body)
          end
        end

        context 'when ascending by name' do
          let(:sort_param) { 'name' }

          let(:expected_body) do
            {
              data: [
                {
                  id: author_5.id,
                  type: 'author',
                  attributes: { name: 'Gabriel Souza', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_1.id,
                  type: 'author',
                  attributes: { name: 'Hugo Alencar', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_3.id,
                  type: 'author',
                  attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_2.id,
                  type: 'author',
                  attributes: { name: 'Luciana Ferreira', nationality: default_nationality, biography: default_biography }
                },
                {
                  id: author_4.id,
                  type: 'author',
                  attributes: { name: 'Luciana Santos', nationality: default_nationality, biography: default_biography }
                }
              ],
              metadata: { total_count: 5, total_pages: 1, current_page_items: 5 },
              links: {
                first: { href: '/admin/authors?sort=name&page[offset]=1&page[limit]=20' },
                last: { href: '/admin/authors?sort=name&page[offset]=1&page[limit]=20' },
                next: nil,
                prev: nil
              }
            }
          end

          it 'returns authors ordered by name ascending with metadata and links' do
            expect(response).to have_http_status(:ok)
            expect(parsed_response).to eq(expected_body)
          end
        end
      end

      context 'with pagination and filtering params' do
        let(:params) { { page: { offset: 2, limit: 2 }, filter: { name: 'luc' } } }

        let(:expected_body) do
          {
            data: [
              {
                id: author_4.id,
                type: 'author',
                attributes: { name: 'Luciana Santos', nationality: default_nationality, biography: default_biography }
              }
            ],
            metadata: { total_count: 3, total_pages: 2, current_page_items: 1 },
            links: {
              first: { href: '/admin/authors?filter[name]=luc&page[offset]=1&page[limit]=2' },
              last: { href: '/admin/authors?filter[name]=luc&page[offset]=2&page[limit]=2' },
              next: nil,
              prev: { href: '/admin/authors?filter[name]=luc&page[offset]=1&page[limit]=2' }
            }
          }
        end

        it 'returns the second page of filtered authors with metadata and links' do
          expect(response).to have_http_status(:ok)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'with pagination and sorting params' do
        let(:params) { { page: { offset: 2, limit: 2 }, sort: '-name' } }

        let(:expected_body) do
          {
            data: [
              {
                id: author_3.id,
                type: 'author',
                attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_1.id,
                type: 'author',
                attributes: { name: 'Hugo Alencar', nationality: default_nationality, biography: default_biography }
              }
            ],
            metadata: { total_count: 5, total_pages: 3, current_page_items: 2 },
            links: {
              first: { href: '/admin/authors?sort=-name&page[offset]=1&page[limit]=2' },
              last: { href: '/admin/authors?sort=-name&page[offset]=3&page[limit]=2' },
              next: { href: '/admin/authors?sort=-name&page[offset]=3&page[limit]=2' },
              prev: { href: '/admin/authors?sort=-name&page[offset]=1&page[limit]=2' }
            }
          }
        end

        it 'returns the second page using name descending with metadata and links' do
          expect(response).to have_http_status(:ok)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'with filtering and sorting params' do
        let(:params) { { filter: { name: 'luc' }, sort: '-name' } }

        let(:expected_body) do
          {
            data: [
              {
                id: author_4.id,
                type: 'author',
                attributes: { name: 'Luciana Santos', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_2.id,
                type: 'author',
                attributes: { name: 'Luciana Ferreira', nationality: default_nationality, biography: default_biography }
              },
              {
                id: author_3.id,
                type: 'author',
                attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
              }
            ],
            metadata: { total_count: 3, total_pages: 1, current_page_items: 3 },
            links: {
              first: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=1&page[limit]=20' },
              last: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=1&page[limit]=20' },
              next: nil,
              prev: nil
            }
          }
        end

        it 'returns filtered authors ordered by name descending with metadata and links' do
          expect(response).to have_http_status(:ok)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'with pagination, filtering and sorting params' do
        let(:params) { { filter: { name: 'luc' }, page: { offset: 2, limit: 2 }, sort: '-name' } }

        let(:expected_body) do
          {
            data: [
              {
                id: author_3.id,
                type: 'author',
                attributes: { name: 'Luciana Andrade', nationality: default_nationality, biography: default_biography }
              }
            ],
            metadata: { total_count: 3, total_pages: 2, current_page_items: 1 },
            links: {
              first: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=1&page[limit]=2' },
              last: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=2&page[limit]=2' },
              next: nil,
              prev: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=1&page[limit]=2' }
            }
          }
        end

        it 'returns the second page of filtered results using name descending with metadata and links' do
          expect(response).to have_http_status(:ok)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when using ETag and If-None-Match' do
        let(:params) { { filter: { name: 'luc' }, page: { offset: 2, limit: 2 }, sort: '-name' } }
        let(:etag) { response.headers['ETag'] }
        let(:second_request) { get(admin_authors_path, headers: second_request_headers, params: params) }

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
            author_2.update(name: 'English Author')
            second_request
          end

          it 'returns ok with a non-empty JSON body' do
            expect(response).to have_http_status(:ok)
            expect(response.body).to be_present
          end
        end
      end
    end

    context 'when error' do
      context 'when "Bad Request" error' do
        let(:params) { { sort: 'code' } }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Invalid sort field',
                detail: "The sort field 'code' is not allowed",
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

      context 'when authentication fails' do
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

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
          expect(parsed_response).to eq(expected_body)
        end
      end
    end
  end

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

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:attributes) do
          {
            name: 'Maria Silva',
            nationality: 'Brasileira',
            biography: 'Escritora de ficção científica.'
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

        before { subject }

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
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

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:author) { create(:author) }
        let(:author_id) { author.id }
        let(:attributes) { { name: 'X', nationality: 'Y', biography: 'Z' } }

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

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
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

    let!(:author) { create(:author) }

    context 'when success' do
      let(:author_id) { author.id }

      it 'removes the author' do
        expect { request }.to change(Author, :count).by(-1)

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
      end
    end

    context 'when error' do
      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }
        let(:author_id) { author.id }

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

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
          expect(parsed_response).to eq(expected_body)
        end
      end

      context 'when author has books' do
        let(:author_id) { author.id }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Deletion not allowed',
                detail: 'This Author cannot be deleted while it has one or more books.',
                code: 'resource_has_dependent_books',
                source: {}
              }
            ]
          }
        end

        before do
          book = create(:book)
          book.authors << author
        end

        it 'returns unprocessable content and does not remove the author' do
          expect { request }.not_to change(Author, :count)

          expect(response).to have_http_status(:unprocessable_content)
          expect(parsed_response).to eq(expected_body)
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
end
