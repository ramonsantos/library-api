# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Loan, type: :model do
  include ActiveSupport::Testing::TimeHelpers

  context 'when associations' do
    it { is_expected.to belong_to(:reader) }
    it { is_expected.to belong_to(:book_copy) }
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
      let(:book_copy) { create(:book_copy) }
      let(:loan) { build(:loan, reader: reader, book_copy: book_copy) }

      let(:reader) do
        create(
          :reader, current_borrowed_book_copy_ids: [
            SecureRandom.uuid,
            SecureRandom.uuid,
            SecureRandom.uuid
          ]
        )
      end

      before { loan.validate }

      it { expect(loan.errors.of_kind?(:reader, :too_many_borrowed_books)).to be(true) }
    end
  end

  context 'when register!' do
    let(:reader) { create(:reader) }
    let(:book_copy) { create(:book_copy) }
    let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }

    before { travel_to(frozen_time) }

    it 'creates the loan and updates book copy and reader' do
      loan = described_class.register!(reader: reader, book_copy: book_copy)

      expect(loan.borrowed_at).to eq(frozen_time)
      expect(loan.expected_return_at).to eq(frozen_time + 7.days)
      expect(loan.returned_at).to be_nil
      expect(book_copy.reload.status).to eq('borrowed')
      expect(reader.reload.current_borrowed_book_copy_ids).to eq([book_copy.id])
    end
  end

  context 'when return!' do
    let(:reader) { create(:reader) }
    let(:book_copy) { create(:book_copy) }
    let(:frozen_time) { Time.zone.parse('2026-05-29 12:00:00') }
    let(:loan) { described_class.register!(reader: reader, book_copy: book_copy) }

    before { travel_to(frozen_time) }

    context 'when success' do
      it 'marks the loan as returned and updates book copy and reader' do
        loan.return!

        expect(loan.reload.returned_at).to eq(frozen_time)
        expect(book_copy.reload.status).to eq('available')
        expect(reader.reload.current_borrowed_book_copy_ids).to eq([])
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
end
