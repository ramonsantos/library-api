# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::BooksController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:admin_user) }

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

      it 'creates a new book linked to the authors' do
        expect { request }.to change(Book, :count).from(0).to(1)

        expect(response).to have_http_status(:created)
        expect(parsed_response).to eq(expected_body)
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

          it 'returns a 400 status code' do
            expect(response).to have_http_status(:bad_request)
            expect(parsed_response).to eq(expected_body)
          end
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

          it 'returns a 400 status code' do
            expect(response).to have_http_status(:bad_request)
            expect(parsed_response).to eq(expected_body)
          end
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

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
          expect(parsed_response).to eq(expected_body)
        end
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

          it 'returns a 404 status code' do
            expect(response).to have_http_status(:not_found)
            expect(parsed_response).to eq(expected_body)
          end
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

          it 'returns a 404 status code' do
            expect(response).to have_http_status(:not_found)
            expect(parsed_response).to eq(expected_body)
          end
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

          it 'returns a 409 status code' do
            expect(response).to have_http_status(:conflict)
            expect(parsed_response).to eq(expected_body)
          end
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
      )
    end

    context 'when success' do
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

      it 'returns the book' do
        request

        expect(response).to have_http_status(:ok)
        expect(parsed_response).to eq(expected_body)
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

        before { book_record }

        before { subject }

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
          expect(parsed_response).to eq(expected_body)
        end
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

        it 'returns a 404 status code' do
          expect(response).to have_http_status(:not_found)
          expect(parsed_response).to eq(expected_body)
        end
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

      it 'updates the book' do
        expect { request }.to change(fetch_attributes_proc, :call).from(initial_values).to(updated_values)

        expect(response).to have_http_status(:ok)
        expect(parsed_response).to eq(expected_body)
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

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
          expect(parsed_response).to eq(expected_body)
        end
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

        it 'returns a 400 status code' do
          expect(response).to have_http_status(:bad_request)
          expect(parsed_response).to eq(expected_body)
        end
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

        it 'returns a 404 status code' do
          expect(response).to have_http_status(:not_found)
          expect(parsed_response).to eq(expected_body)
        end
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

        it 'returns a 422 status code' do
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

      it 'removes the book' do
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

        it 'returns a 401 status code' do
          expect(response).to have_http_status(:unauthorized)
          expect(parsed_response).to eq(expected_body)
        end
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

        it 'returns a 404 status code' do
          expect(response).to have_http_status(:not_found)
          expect(parsed_response).to eq(expected_body)
        end
      end
    end
  end
end
