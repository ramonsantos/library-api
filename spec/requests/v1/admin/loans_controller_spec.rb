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

  describe 'GET /admin/loans' do
    subject(:request) { get(admin_loans_path, headers: headers, params: params) }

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

    context 'when there are no loans' do
      let(:expected_data) { [] }
      let(:expected_total_count) { 0 }
      let(:expected_total_pages) { 1 }
      let(:expected_current_page_items) { 0 }
      let(:expected_link_first) { { href: '/admin/loans?page[offset]=1&page[limit]=20' } }
      let(:expected_link_last) { { href: '/admin/loans?page[offset]=1&page[limit]=20' } }
      let(:expected_link_next) { nil }
      let(:expected_link_prev) { nil }

      before { subject }

      it { expect(response).to be_correct_response(:ok, expected_body) }
    end

    context 'when there are loans' do
      let(:reader_a) { create(:reader, email: 'reader.a@example.com', cpf: '88073706032') }
      let(:reader_b) { create(:reader, email: 'reader.b@example.com', cpf: '52998224725') }
      let(:book) { create(:book) }

      let(:loan_1) do
        create(
          :loan,
          reader: reader_a,
          book_copy: create(:book_copy, book: book),
          borrowed_at: frozen_time - 4.days,
          expected_return_at: frozen_time + 3.days
        )
      end

      let(:loan_2) do
        create(
          :loan,
          reader: reader_a,
          book_copy: create(:book_copy, book: book),
          borrowed_at: frozen_time - 2.days,
          expected_return_at: frozen_time + 5.days
        )
      end

      let(:loan_3) do
        create(
          :loan,
          reader: reader_b,
          book_copy: create(:book_copy, book: book),
          borrowed_at: frozen_time - 1.day,
          expected_return_at: frozen_time + 6.days
        )
      end

      let(:loan_4) do
        create(
          :loan,
          :returned,
          reader: reader_b,
          book_copy: create(:book_copy, book: book),
          borrowed_at: frozen_time - 5.days,
          expected_return_at: frozen_time + 2.days,
          returned_at: frozen_time - 3.days
        )
      end

      let(:expected_loan_1) do
        JSON.parse(Admin::LoanSerializer.new(loan_1).serializable_hash.to_json, symbolize_names: true)[:data]
      end

      let(:expected_loan_2) do
        JSON.parse(Admin::LoanSerializer.new(loan_2).serializable_hash.to_json, symbolize_names: true)[:data]
      end

      let(:expected_loan_3) do
        JSON.parse(Admin::LoanSerializer.new(loan_3).serializable_hash.to_json, symbolize_names: true)[:data]
      end

      let(:expected_loan_4) do
        JSON.parse(Admin::LoanSerializer.new(loan_4).serializable_hash.to_json, symbolize_names: true)[:data]
      end

      before do
        loan_1
        loan_2
        loan_3
        loan_4

        subject
      end

      context 'without params' do
        let(:expected_data) { [expected_loan_3, expected_loan_2, expected_loan_1, expected_loan_4] }
        let(:expected_total_count) { 4 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 4 }
        let(:expected_link_first) { { href: '/admin/loans?page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/admin/loans?page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with pagination params' do
        let(:params) { { page: { offset: 2, limit: 2 } } }
        let(:expected_data) { [expected_loan_1, expected_loan_4] }
        let(:expected_total_count) { 4 }
        let(:expected_total_pages) { 2 }
        let(:expected_current_page_items) { 2 }
        let(:expected_link_first) { { href: '/admin/loans?page[offset]=1&page[limit]=2' } }
        let(:expected_link_last) { { href: '/admin/loans?page[offset]=2&page[limit]=2' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { { href: '/admin/loans?page[offset]=1&page[limit]=2' } }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with active filter' do
        let(:params) { { filter: { active: 'true' } } }
        let(:expected_data) { [expected_loan_3, expected_loan_2, expected_loan_1] }
        let(:expected_total_count) { 3 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 3 }
        let(:expected_link_first) { { href: '/admin/loans?filter[active]=true&page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/admin/loans?filter[active]=true&page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with reader id filter' do
        let(:params) { { filter: { reader_id: reader_a.id } } }
        let(:expected_data) { [expected_loan_2, expected_loan_1] }
        let(:expected_total_count) { 2 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 2 }
        let(:expected_link_first) { { href: "/admin/loans?filter[reader_id]=#{reader_a.id}&page[offset]=1&page[limit]=20" } }
        let(:expected_link_last) { { href: "/admin/loans?filter[reader_id]=#{reader_a.id}&page[offset]=1&page[limit]=20" } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with book copy id filter' do
        let(:params) { { filter: { book_copy_id: loan_3.book_copy_id } } }
        let(:expected_data) { [expected_loan_3] }
        let(:expected_total_count) { 1 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 1 }
        let(:expected_link_first) do
          { href: "/admin/loans?filter[book_copy_id]=#{loan_3.book_copy_id}&page[offset]=1&page[limit]=20" }
        end
        let(:expected_link_last) do
          { href: "/admin/loans?filter[book_copy_id]=#{loan_3.book_copy_id}&page[offset]=1&page[limit]=20" }
        end
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'with sorting params' do
        let(:params) { { sort: sort_param } }

        context 'when ascending by borrowed_at' do
          let(:sort_param) { 'borrowed_at' }
          let(:expected_data) { [expected_loan_4, expected_loan_1, expected_loan_2, expected_loan_3] }
          let(:expected_total_count) { 4 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 4 }
          let(:expected_link_first) { { href: '/admin/loans?sort=borrowed_at&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/loans?sort=borrowed_at&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when descending by returned' do
          let(:sort_param) { '-returned' }
          let(:expected_data) { [expected_loan_4, expected_loan_1, expected_loan_2, expected_loan_3] }
          let(:expected_total_count) { 4 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 4 }
          let(:expected_link_first) { { href: '/admin/loans?sort=-returned&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/admin/loans?sort=-returned&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end
      end

      context 'with pagination, filtering and sorting params' do
        let(:params) do
          {
            filter: { active: 'true', reader_id: reader_a.id },
            page: { offset: 1, limit: 1 },
            sort: '-borrowed_at'
          }
        end
        let(:expected_data) { [expected_loan_2] }
        let(:expected_total_count) { 2 }
        let(:expected_total_pages) { 2 }
        let(:expected_current_page_items) { 1 }
        let(:expected_link_first) do
          {
            href: "/admin/loans?filter[active]=true&filter[reader_id]=#{reader_a.id}&sort=-borrowed_at&page[offset]=1&page[limit]=1"
          }
        end
        let(:expected_link_last) do
          {
            href: "/admin/loans?filter[active]=true&filter[reader_id]=#{reader_a.id}&sort=-borrowed_at&page[offset]=2&page[limit]=1"
          }
        end
        let(:expected_link_next) do
          {
            href: "/admin/loans?filter[active]=true&filter[reader_id]=#{reader_a.id}&sort=-borrowed_at&page[offset]=2&page[limit]=1"
          }
        end
        let(:expected_link_prev) { nil }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'when using ETag and If-None-Match' do
        let(:params) { { filter: { active: 'true' }, page: { offset: 1, limit: 2 }, sort: '-borrowed_at' } }
        let(:etag) { response.headers['ETag'] }
        let(:second_request) { get(admin_loans_path, headers: second_request_headers, params: params) }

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
            loan_3.update!(returned_at: frozen_time)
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
        let(:params) { { sort: 'reader_id' } }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Invalid sort field',
                detail: "The sort field 'reader_id' is not allowed",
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

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end
    end
  end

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

        context 'when the reader is deactivated' do
          let(:reader) { create(:reader, deactivated_at: Time.current) }

          let(:expected_errors) do
            [
              {
                title: 'Reader inactive',
                detail: 'This reader is deactivated and cannot borrow books',
                code: 'reader_inactive',
                source: { pointer: '/data/attributes/reader' }
              }
            ]
          end

          before { subject }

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
