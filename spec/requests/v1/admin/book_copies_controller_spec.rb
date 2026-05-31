# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::BookCopiesController, type: :request do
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

      it do
        expect { request }.to change(BookCopy, :count).from(0).to(1)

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

          it { expect(response).to be_correct_response(:not_found, expected_body) }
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

          it { expect(response).to be_correct_response(:conflict, expected_body) }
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

          it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
        end
      end
    end
  end

  describe 'PATCH /admin/books/:book_id/book_copies/:id/discard' do
    subject(:request) do
      patch(discard_admin_book_book_copy_path(book_id, book_copy_id), headers: headers, params: params.to_json)
    end

    let(:book) { create(:book) }
    let(:book_copy) { create(:book_copy, book: book) }
    let(:book_id) { book.id }
    let(:book_copy_id) { book_copy.id }
    let(:discard_status) { 'lost' }

    let(:params) do
      {
        data: {
          type: 'book_copy',
          attributes: {
            status: discard_status
          }
        }
      }
    end

    before do
      book
      book_copy
    end

    context 'when success' do
      let(:initial_attributes) { ['available', nil] }
      let(:updated_attributes) { ['lost', frozen_time] }
      let(:frozen_time) { Time.zone.parse('2026-05-31 12:00:00') }

      before { Timecop.freeze(frozen_time) }

      it 'soft deletes the book copy with the given status' do
        expect do
          request
        end.to change { book_copy.reload.slice(:status, :deleted_at).values }.from(initial_attributes).to(updated_attributes)

        expect(response).to have_http_status(:no_content)
        expect(response.body).to be_blank
      end
    end

    context 'when success with an active loan' do
      let(:reader) { create(:reader) }
      let(:loan) { Loan.register!(reader: reader, book_copy: book_copy) }
      let(:frozen_time) { Time.zone.parse('2026-05-31 12:00:00') }

      before do
        loan
        Timecop.freeze(frozen_time)
      end

      it 'returns the loan and soft deletes the book copy' do
        expect { request }.to change { loan.reload.returned_at }.from(nil).to(frozen_time)

        expect(book_copy.reload.slice(:status, :deleted_at).values).to eq(['lost', frozen_time])
        expect(response).to have_http_status(:no_content)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      before { subject }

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

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :operator) }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when "Not Found" error' do
        let(:book_copy_id) { '00000000-0000-0000-0000-000000000000' }

        let(:expected_errors) do
          [
            {
              title: 'Resource not found',
              detail: 'The BookCopy with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        end

        it { expect(response).to be_correct_response(:not_found, expected_body) }
      end

      context 'when Unprocessable Content error' do
        let(:discard_status) { 'available' }

        let(:expected_errors) do
          [
            {
              title: 'Invalid discard status',
              detail: 'The status must be lost or discarded',
              code: 'invalid_discard_status',
              source: {
                pointer: '/data/attributes/status'
              }
            }
          ]
        end

        it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
      end
    end
  end
end
