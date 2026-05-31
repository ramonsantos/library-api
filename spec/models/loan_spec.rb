# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Loan, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  context 'when associations' do
    it { is_expected.to belong_to(:reader) }
    it { is_expected.to belong_to(:book_copy).inverse_of(:loans) }
  end

  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:borrowed_at) }
      it { is_expected.to validate_presence_of(:expected_return_at) }
    end

    context 'when book_copy is not available' do
      let(:reader) { create(:reader) }
      let(:book_copy) { create(:book_copy, status: :borrowed) }
      let(:loan) { build(:loan, reader: reader, book_copy: book_copy) }

      before { loan.validate }

      it { expect(loan.errors.of_kind?(:book_copy, :book_copy_not_available)).to be(true) }
    end

    context 'when reader exceeds borrow limit' do
      let(:reader) { create(:reader) }
      let(:book) { create(:book) }
      let(:book_copy) { create(:book_copy, book: book) }
      let(:loan) { build(:loan, reader: reader, book_copy: book_copy) }

      before do
        3.times do
          described_class.register!(reader: reader, book_copy: create(:book_copy, book: book))
        end

        loan.validate
      end

      it { expect(loan.errors.of_kind?(:reader, :too_many_borrowed_books)).to be(true) }
    end

    context 'when reader is deactivated' do
      let(:reader) { create(:reader, deactivated_at: Time.current) }
      let(:book_copy) { create(:book_copy) }
      let(:loan) { build(:loan, reader: reader, book_copy: book_copy) }

      before { loan.validate }

      it { expect(loan.errors.of_kind?(:reader, :reader_inactive)).to be(true) }
    end
  end

  context 'when register!' do
    let(:reader) { create(:reader) }
    let(:book_copy) { create(:book_copy) }
    let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }

    before { travel_to(frozen_time) }

    it 'creates the loan and updates book copy status' do
      loan = described_class.register!(reader: reader, book_copy: book_copy)

      expect(loan.borrowed_at).to eq(frozen_time)
      expect(loan.expected_return_at).to eq(frozen_time + 7.days)
      expect(loan.returned_at).to be_nil
      expect(book_copy.reload.status).to eq('borrowed')
      expect(reader.loans.active.count).to eq(1)
    end
  end

  context 'when return!' do
    let(:reader) { create(:reader) }
    let(:book_copy) { create(:book_copy) }
    let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }
    let(:loan) { described_class.register!(reader: reader, book_copy: book_copy) }

    before { travel_to(frozen_time) }

    context 'when success' do
      it 'marks the loan as returned and updates book copy status' do
        loan.return!

        expect(loan.reload.returned_at).to eq(frozen_time)
        expect(book_copy.reload.status).to eq('available')
        expect(reader.loans.active.count).to eq(0)
      end
    end

    context 'when the loan was already returned' do
      before { loan.return! }

      it 'raises a validation error' do
        expect { loan.return! }.to raise_error(ActiveRecord::RecordInvalid) do |error|
          expect(error.record.errors.of_kind?(:returned_at, :already_returned)).to be(true)
        end
      end
    end
  end

  context 'when scopes' do
    describe '.by_active_filter' do
      subject(:result) { described_class.by_active_filter(filter_value) }

      let(:book) { create(:book) }
      let(:reader) { create(:reader, email: 'active.filter@example.com', cpf: '88073706032') }
      let!(:active_loan) { create(:loan, reader: reader, book_copy: create(:book_copy, book: book)) }

      let!(:returned_loan) do
        create(:loan, :returned, reader: reader, book_copy: create(:book_copy, book: book))
      end

      context 'when filter value is blank' do
        let(:filter_value) { nil }
        let(:expected_result) { [active_loan, returned_loan] }

        it { expect(subject).to match_array(expected_result) }
      end

      context 'when filter value is true' do
        let(:filter_value) { 'true' }
        let(:expected_result) { [active_loan] }

        it { expect(subject).to match_array(expected_result) }
      end

      context 'when filter value is false' do
        let(:filter_value) { 'false' }
        let(:expected_result) { [returned_loan] }

        it { expect(subject).to match_array(expected_result) }
      end
    end

    describe '.by_reader_id_filter' do
      subject(:result) { described_class.by_reader_id_filter(filter_reader_id) }

      let(:book) { create(:book) }
      let(:reader) { create(:reader, email: 'reader.one@example.com', cpf: '88073706032') }
      let(:other_reader) { create(:reader, email: 'reader.two@example.com', cpf: '52998224725') }
      let!(:loan) { create(:loan, reader: reader, book_copy: create(:book_copy, book: book)) }
      let!(:other_loan) { create(:loan, reader: other_reader, book_copy: create(:book_copy, book: book)) }

      context 'when reader id is blank' do
        let(:filter_reader_id) { nil }
        let(:expected_result) { [loan, other_loan] }

        it { expect(subject).to match_array(expected_result) }
      end

      context 'when reader id is present' do
        let(:filter_reader_id) { reader.id }
        let(:expected_result) { [loan] }

        it { expect(subject).to match_array(expected_result) }
      end
    end

    describe '.by_book_copy_id_filter' do
      subject(:result) { described_class.by_book_copy_id_filter(filter_book_copy_id) }

      let(:book) { create(:book) }
      let(:reader) { create(:reader, email: 'copy.filter@example.com', cpf: '88073706032') }
      let(:book_copy) { create(:book_copy, book: book) }
      let(:other_book_copy) { create(:book_copy, book: book) }
      let!(:loan) { create(:loan, reader: reader, book_copy: book_copy) }
      let!(:other_loan) { create(:loan, reader: reader, book_copy: other_book_copy) }

      context 'when book copy id is blank' do
        let(:filter_book_copy_id) { nil }
        let(:expected_result) { [loan, other_loan] }

        it { expect(subject).to match_array(expected_result) }
      end

      context 'when book copy id is present' do
        let(:filter_book_copy_id) { book_copy.id }
        let(:expected_result) { [loan] }

        it { expect(subject).to match_array(expected_result) }
      end
    end
  end
end
