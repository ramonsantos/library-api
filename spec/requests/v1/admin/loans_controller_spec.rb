# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::LoansController, type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:admin_user) }
  let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }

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

  before { travel_to(frozen_time) }

  describe 'POST /admin/loans' do
    subject(:request) { post(admin_loans_path, headers: headers, params: params.to_json) }

    let(:reader) { create(:reader) }
    let(:book_copy) { create(:book_copy) }
    let(:reader_id) { reader.id }
    let(:book_copy_id) { book_copy.id }

    let(:params) do
      {
        data: {
          type: 'loan',
          relationships: {
            reader: {
              data: {
                type: 'reader',
                id: reader_id
              }
            },
            book_copy: {
              data: {
                type: 'book_copy',
                id: book_copy_id
              }
            }
          }
        }
      }
    end

    before do
      reader
      book_copy
    end

    context 'when success' do
      let(:loan_record) { Loan.last }

      let(:expected_body) do
        JSON.parse(Admin::LoanSerializer.new(loan_record).serializable_hash.to_json, symbolize_names: true)
      end

      it 'registers the loan' do
        expect { request }.to change(Loan, :count).from(0).to(1)

        expect(book_copy.reload.status).to eq('borrowed')
        expect(reader.loans.active.count).to eq(1)
        expect(loan_record.expected_return_at).to eq(frozen_time + 7.days)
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
                type: 'loan'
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

        let(:expected_errors) do
          [
            {
              title: 'Unauthorized',
              detail: 'Invalid email or password',
              code: 'unauthorized',
              source: {}
            }
          ]
        end

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, { errors: expected_errors }) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :library_manager) }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when "Not Found" error' do
        context 'when the reader id does not exist' do
          let(:reader_id) { '00000000-0000-0000-0000-000000000000' }

          let(:expected_errors) do
            [
              {
                title: 'Resource not found',
                detail: 'The Reader with the given id was not found',
                code: 'resource_not_found',
                source: {}
              }
            ]
          end

          before { subject }

          it { expect(response).to be_correct_response(:not_found, expected_body) }
        end

        context 'when the book copy id does not exist' do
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

          before { subject }

          it { expect(response).to be_correct_response(:not_found, expected_body) }
        end
      end

      context 'when "Unprocessable Content" error' do
        context 'when the book copy is not available' do
          let(:book_copy) { create(:book_copy, status: :borrowed) }

          let(:expected_errors) do
            [
              {
                title: 'Book copy unavailable',
                detail: 'The book copy is not available for loan',
                code: 'book_copy_not_available',
                source: { pointer: '/data/attributes/book_copy' }
              }
            ]
          end

          before { subject }

          it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
        end

        context 'when the reader already has three borrowed book copies' do
          let(:reader) { create(:reader) }

          let(:expected_errors) do
            [
              {
                title: 'Borrow limit reached',
                detail: 'The reader already has the maximum number of borrowed book copies',
                code: 'too_many_borrowed_books',
                source: { pointer: '/data/attributes/reader' }
              }
            ]
          end

          before do
            shared_book = book_copy.book

            3.times do
              Loan.register!(reader: reader, book_copy: create(:book_copy, book: shared_book))
            end

            subject
          end

          it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
        end
      end
    end
  end

  describe 'PATCH /admin/loans/:id/return' do
    subject(:request) { patch(return_admin_loan_path(loan_id), headers: headers) }

    let(:reader) { create(:reader) }
    let(:book_copy) { create(:book_copy) }
    let(:loan) { Loan.register!(reader: reader, book_copy: book_copy) }
    let(:loan_id) { loan.id }

    let(:fetch_loan_state_proc) do
      proc do
        record = Loan.find(loan_id)
        [
          record.returned_at,
          BookCopy.find(book_copy.id).status,
          Reader.find(reader.id).loans.active.count
        ]
      end
    end

    before { loan }

    context 'when success' do
      let(:initial_state) { [nil, 'borrowed', 1] }
      let(:returned_state) { [frozen_time, 'available', 0] }

      let(:expected_body) do
        JSON.parse(Admin::LoanSerializer.new(loan.reload).serializable_hash.to_json, symbolize_names: true)
      end

      it 'returns the loan' do
        expect { request }.to change(fetch_loan_state_proc, :call).from(initial_state).to(returned_state)

        expect(response).to be_correct_response(:ok, expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }

        let(:expected_errors) do
          [
            {
              title: 'Unauthorized',
              detail: 'Invalid email or password',
              code: 'unauthorized',
              source: {}
            }
          ]
        end

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :library_manager) }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when "Not Found" error' do
        let(:loan_id) { '00000000-0000-0000-0000-000000000000' }

        let(:expected_errors) do
          [
            {
              title: 'Resource not found',
              detail: 'The Loan with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        end

        before { subject }

        it { expect(response).to be_correct_response(:not_found, expected_body) }
      end

      context 'when "Unprocessable Content" error' do
        context 'when the loan was already returned' do
          let(:expected_errors) do
            [
              {
                title: 'Loan already returned',
                detail: 'This loan has already been returned',
                code: 'already_returned',
                source: { pointer: '/data/attributes/returned_at' }
              }
            ]
          end

          before do
            loan.return!
            subject
          end

          it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
        end
      end
    end
  end
end
