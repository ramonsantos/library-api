# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookCopyDiscardService do
  subject(:call_service) { described_class.call(book_copy: book_copy, status: status) }

  let(:book_copy) { create(:book_copy) }
  let(:reader) { create(:reader) }
  let(:status) { 'lost' }
  let(:frozen_time) { Time.zone.parse('2026-05-31 12:00:00') }

  before { Timecop.freeze(frozen_time) }

  context 'when success' do
    context 'when status is lost' do
      it 'updates status and soft deletes the book copy' do
        call_service

        book_copy.reload
        expect(book_copy.status).to eq('lost')
        expect(book_copy.deleted_at).to be_present
        expect(BookCopy.find_by(id: book_copy.id)).to be_nil
      end
    end

    context 'when status is discarded' do
      let(:status) { 'discarded' }

      it 'updates status and soft deletes the book copy' do
        call_service

        book_copy.reload
        expect(book_copy.status).to eq('discarded')
        expect(book_copy.deleted_at).to be_present
      end
    end

    context 'when the book copy has an active loan' do
      let(:book_copy) { create(:book_copy) }
      let(:loan) { create(:loan, reader: reader, book_copy: book_copy) }

      before do
        loan
        book_copy.update!(status: :borrowed)
      end

      it 'returns the active loan and soft deletes the book copy' do
        expect { call_service }.to change { loan.reload.returned_at }.from(nil).to(frozen_time)

        book_copy.reload
        expect(book_copy.status).to eq('lost')
        expect(book_copy.deleted_at).to be_present
      end
    end

    context 'when the book copy has only a returned loan' do
      let(:book_copy) { create(:book_copy, status: :available) }
      let(:loan) { create(:loan, :returned, reader: reader, book_copy: book_copy) }

      before { loan }

      it 'does not change the loan attributes' do
        expect { call_service }.not_to(change { loan.reload.attributes })
      end
    end
  end

  context 'when error' do
    context 'when status is invalid' do
      let(:status) { 'available' }

      it 'raises RecordInvalid' do
        expect { call_service }.to raise_error(ActiveRecord::RecordInvalid) do |error|
          expect(error.record.errors.details[:status]).to include(hash_including(error: :invalid_discard_status))
        end
      end
    end
  end
end
