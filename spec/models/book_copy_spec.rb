# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookCopy, type: :model do
  context 'associations' do
    it { is_expected.to belong_to(:book) }
    it { is_expected.to have_many(:loans) }
  end

  context 'validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:rfid_tag) }
    end

    context 'when uniqueness' do
      subject { build(:book_copy, book: create(:book)) }

      it { is_expected.to validate_uniqueness_of(:rfid_tag) }
    end
  end

  context 'enums' do
    context 'when "status" enum' do
      let(:expected_enum) do
        {
          available: 'available',
          borrowed: 'borrowed',
          lost: 'lost',
          discarded: 'discarded'
        }
      end

      it { is_expected.to define_enum_for(:status).with_values(expected_enum).backed_by_column_of_type(:enum) }
    end
  end

  describe '#destroy' do
    let(:book_copy) { create(:book_copy) }

    it 'excludes destroyed records from the default scope' do
      expect { book_copy.destroy }.to change { book_copy.reload.deleted_at }.from(nil)

      expect(described_class.find_by(id: book_copy.id)).to be_nil
      expect(described_class.with_deleted.find(book_copy.id)).to eq(book_copy)
    end
  end
end
