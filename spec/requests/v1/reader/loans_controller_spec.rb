# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Reader::LoansController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:reader_user) }
  let(:reader) { user.reader }
  let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }

  before { Timecop.freeze(frozen_time) }

  describe 'GET /reader/loans' do
    subject(:request) { get(reader_loans_path, headers: headers, params: params) }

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

    context 'when success' do
      context 'when there are no loans' do
        let(:expected_data) { [] }
        let(:expected_total_count) { 0 }
        let(:expected_total_pages) { 1 }
        let(:expected_current_page_items) { 0 }
        let(:expected_link_first) { { href: '/reader/loans?page[offset]=1&page[limit]=20' } }
        let(:expected_link_last) { { href: '/reader/loans?page[offset]=1&page[limit]=20' } }
        let(:expected_link_next) { nil }
        let(:expected_link_prev) { nil }

        before { subject }

        it { expect(response).to be_correct_response(:ok, expected_body) }
      end

      context 'when there are loans' do
        let(:other_reader) { create(:reader, email: 'other.reader@example.com', cpf: '52998224725') }
        let(:book) { create(:book) }

        let(:loan_1) do
          create(
            :loan,
            reader: reader,
            book_copy: create(:book_copy, book: book),
            borrowed_at: frozen_time - 4.days,
            expected_return_at: frozen_time + 3.days
          )
        end

        let(:loan_2) do
          create(
            :loan,
            reader: reader,
            book_copy: create(:book_copy, book: book),
            borrowed_at: frozen_time - 2.days,
            expected_return_at: frozen_time + 5.days
          )
        end

        let(:loan_4) do
          create(
            :loan,
            :returned,
            reader: reader,
            book_copy: create(:book_copy, book: book),
            borrowed_at: frozen_time - 5.days,
            expected_return_at: frozen_time + 2.days,
            returned_at: frozen_time - 3.days
          )
        end

        let(:loan_3) do
          create(
            :loan,
            reader: reader,
            book_copy: create(:book_copy, book: book),
            borrowed_at: frozen_time - 1.day,
            expected_return_at: frozen_time + 6.days
          )
        end

        let(:other_reader_loan) do
          create(
            :loan,
            reader: other_reader,
            book_copy: create(:book_copy, book: book),
            borrowed_at: frozen_time - 1.hour
          )
        end

        let(:expected_loan_1) do
          JSON.parse(Reader::LoanSerializer.new(loan_1).serializable_hash.to_json, symbolize_names: true)[:data]
        end

        let(:expected_loan_2) do
          JSON.parse(Reader::LoanSerializer.new(loan_2).serializable_hash.to_json, symbolize_names: true)[:data]
        end

        let(:expected_loan_3) do
          JSON.parse(Reader::LoanSerializer.new(loan_3).serializable_hash.to_json, symbolize_names: true)[:data]
        end

        let(:expected_loan_4) do
          JSON.parse(Reader::LoanSerializer.new(loan_4).serializable_hash.to_json, symbolize_names: true)[:data]
        end

        before do
          loan_1
          loan_2
          loan_4
          loan_3
          other_reader_loan

          subject
        end

        context 'without params' do
          let(:expected_data) { [expected_loan_3, expected_loan_2, expected_loan_1, expected_loan_4] }
          let(:expected_total_count) { 4 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 4 }
          let(:expected_link_first) { { href: '/reader/loans?page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/loans?page[offset]=1&page[limit]=20' } }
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
          let(:expected_link_first) { { href: '/reader/loans?page[offset]=1&page[limit]=2' } }
          let(:expected_link_last) { { href: '/reader/loans?page[offset]=2&page[limit]=2' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { { href: '/reader/loans?page[offset]=1&page[limit]=2' } }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with active filter' do
          let(:params) { { filter: { active: 'true' } } }
          let(:expected_data) { [expected_loan_3, expected_loan_2, expected_loan_1] }
          let(:expected_total_count) { 3 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 3 }
          let(:expected_link_first) { { href: '/reader/loans?filter[active]=true&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/loans?filter[active]=true&page[offset]=1&page[limit]=20' } }
          let(:expected_link_next) { nil }
          let(:expected_link_prev) { nil }

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'with returned filter' do
          let(:params) { { filter: { active: 'false' } } }
          let(:expected_data) { [expected_loan_4] }
          let(:expected_total_count) { 1 }
          let(:expected_total_pages) { 1 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_first) { { href: '/reader/loans?filter[active]=false&page[offset]=1&page[limit]=20' } }
          let(:expected_link_last) { { href: '/reader/loans?filter[active]=false&page[offset]=1&page[limit]=20' } }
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
            let(:expected_link_first) { { href: '/reader/loans?sort=borrowed_at&page[offset]=1&page[limit]=20' } }
            let(:expected_link_last) { { href: '/reader/loans?sort=borrowed_at&page[offset]=1&page[limit]=20' } }
            let(:expected_link_next) { nil }
            let(:expected_link_prev) { nil }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end

          context 'when descending by borrowed_at' do
            let(:sort_param) { '-borrowed_at' }
            let(:expected_data) { [expected_loan_3, expected_loan_2, expected_loan_1, expected_loan_4] }
            let(:expected_total_count) { 4 }
            let(:expected_total_pages) { 1 }
            let(:expected_current_page_items) { 4 }
            let(:expected_link_first) { { href: '/reader/loans?sort=-borrowed_at&page[offset]=1&page[limit]=20' } }
            let(:expected_link_last) { { href: '/reader/loans?sort=-borrowed_at&page[offset]=1&page[limit]=20' } }
            let(:expected_link_next) { nil }
            let(:expected_link_prev) { nil }

            it { expect(response).to be_correct_response(:ok, expected_body) }
          end
        end

        context 'with pagination, filtering and sorting params' do
          let(:expected_data) { [expected_loan_3] }
          let(:expected_total_count) { 3 }
          let(:expected_total_pages) { 3 }
          let(:expected_current_page_items) { 1 }
          let(:expected_link_prev) { nil }

          let(:params) do
            {
              filter: { active: 'true' },
              page: { offset: 1, limit: 1 },
              sort: '-borrowed_at'
            }
          end

          let(:expected_link_first) do
            { href: '/reader/loans?filter[active]=true&sort=-borrowed_at&page[offset]=1&page[limit]=1' }
          end

          let(:expected_link_last) do
            { href: '/reader/loans?filter[active]=true&sort=-borrowed_at&page[offset]=3&page[limit]=1' }
          end

          let(:expected_link_next) do
            { href: '/reader/loans?filter[active]=true&sort=-borrowed_at&page[offset]=2&page[limit]=1' }
          end

          it { expect(response).to be_correct_response(:ok, expected_body) }
        end

        context 'when using ETag and If-None-Match' do
          let(:params) { { filter: { active: 'true' }, page: { offset: 1, limit: 2 }, sort: '-borrowed_at' } }
          let(:etag) { response.headers['ETag'] }
          let(:second_request) { get(reader_loans_path, headers: second_request_headers, params: params) }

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
    end

    context 'when error' do
      context 'when "Bad Request" error' do
        let(:params) { { sort: 'returned' } }

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Invalid sort field',
                detail: "The sort field 'returned' is not allowed",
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
