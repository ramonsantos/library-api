# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::BookCopiesController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:admin_user) }

  describe 'POST /admin/books/:book_id/book_copies' do
    subject(:request) { post(admin_book_book_copies_path(book_id), headers: headers, params: params.to_json) }

    let(:book) { create(:book) }
    let(:book_id) { book.id }
    let(:attributes) { { rfid_tag: 'RFID-001' } }

    let(:params) do
      {
        data: {
          type: 'book_copy',
          attributes: attributes
        }
      }
    end

    before { book }

    context 'when success' do
      let(:expected_body) do
        {
          data: {
            id: BookCopy.pick(:id),
            type: 'book_copy',
            attributes: {
              rfid_tag: 'RFID-001',
              status: 'available'
            },
            relationships: {
              book: {
                data: {
                  type: 'book',
                  id: book_id
                }
              }
            }
          }
        }
      end

      it 'creates a new book copy linked to the book' do
        expect { request }.to change(BookCopy, :count).from(0).to(1)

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

        context 'when the attributes block is missing' do
          let(:params) do
            {
              data: {
                type: 'book_copy'
              }
            }
          end

          let(:expected_errors) do
            [
              {
                title: 'Attribute is required',
                detail: "The attribute 'attributes' can't be blank",
                code: 'attribute_blank',
                source: {
                  pointer: '/data/attributes'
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
        context 'when the book id does not exist' do
          let(:book_id) { '00000000-0000-0000-0000-000000000000' }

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
              detail: 'This BookCopy already exists',
              code: 'resource_already_exists',
              source: {}
            }
          ]
        end

        context 'when the rfid_tag is already taken' do
          before do
            create(:book_copy, book: book, rfid_tag: 'RFID-001')
            subject
          end

          it 'returns a 409 status code' do
            expect(response).to have_http_status(:conflict)
            expect(parsed_response).to eq(expected_body)
          end
        end
      end

      context 'when "Unprocessable Content" error' do
        context 'when rfid_tag is blank' do
          let(:attributes) { { rfid_tag: '' } }

          let(:expected_errors) do
            [
              {
                title: 'Attribute is required',
                detail: "The attribute 'rfid_tag' can't be blank",
                code: 'attribute_blank',
                source: { pointer: '/data/attributes/rfid_tag' }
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
  end
end
