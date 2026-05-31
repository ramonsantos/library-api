# frozen_string_literal: true

require 'rails_helper'

RSpec.describe LoanListSortService do
  subject(:result) { described_class.call(Loan.all, sort_param).to_a }

  let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }
  let(:reader) { create(:reader) }
  let(:book) { create(:book) }

  let!(:older_active_loan) do
    create(:loan, reader: reader, book_copy: create(:book_copy, book: book), borrowed_at: frozen_time - 2.days)
  end

  let!(:newer_active_loan) do
    create(:loan, reader: reader, book_copy: create(:book_copy, book: book), borrowed_at: frozen_time - 1.day)
  end

  let!(:returned_loan) do
    create(
      :loan,
      :returned,
      reader: reader,
      book_copy: create(:book_copy, book: book),
      borrowed_at: frozen_time - 3.days,
      returned_at: frozen_time - 1.day
    )
  end

  before { Timecop.freeze(frozen_time) }

  context 'when sort is blank' do
    let(:sort_param) { nil }
    let(:expected_result) { [newer_active_loan, older_active_loan, returned_loan] }

    it 'orders by borrowed_at descending' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sorting ascending by borrowed_at' do
    let(:sort_param) { 'borrowed_at' }
    let(:expected_result) { [returned_loan, older_active_loan, newer_active_loan] }

    it 'orders by borrowed_at ascending' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sorting descending by borrowed_at' do
    let(:sort_param) { '-borrowed_at' }
    let(:expected_result) { [newer_active_loan, older_active_loan, returned_loan] }

    it 'orders by borrowed_at descending' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sorting ascending by returned' do
    let(:sort_param) { 'returned' }
    let(:expected_result) { [older_active_loan, newer_active_loan, returned_loan] }

    it 'orders active loans first' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sorting descending by returned' do
    let(:sort_param) { '-returned' }
    let(:expected_result) { [returned_loan, older_active_loan, newer_active_loan] }

    it 'orders returned loans first' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sorting by multiple fields' do
    let(:sort_param) { 'returned,-borrowed_at' }
    let(:expected_result) { [newer_active_loan, older_active_loan, returned_loan] }

    it 'applies returned first then borrowed_at descending within each group' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sort includes an unsupported field' do
    let(:sort_param) { 'reader_id' }

    it 'raises a bad request error' do
      expect { described_class.call(Loan.all, sort_param) }.to raise_error(Errors::BadRequestError) do |error|
        expect(error.error_code).to eq(:invalid_sort_field)
        expect(error.parameter).to eq(:sort)
        expect(error.detail_value).to eq('reader_id')
      end
    end
  end
end
