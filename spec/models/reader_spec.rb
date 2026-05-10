# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Reader, type: :model do
  context 'when associations' do
    it { is_expected.to have_one(:reader_user).dependent(:destroy) }
  end

  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_presence_of(:email) }
      it { is_expected.to validate_presence_of(:cpf) }
      it { is_expected.to validate_presence_of(:card_number) }
    end

    context 'when uniqueness' do
      subject { build(:reader) }

      it { is_expected.to validate_uniqueness_of(:email) }
      it { is_expected.to validate_uniqueness_of(:cpf).case_insensitive }
      it { is_expected.to validate_uniqueness_of(:card_number).case_insensitive }
    end

    context 'when current_borrowed_book_ids size limit' do
      let(:borrowed_ids) do
        [
          '11111111-1111-4111-8111-111111111111',
          '22222222-2222-4222-8222-222222222222',
          '33333333-3333-4333-8333-333333333333',
          '44444444-4444-4444-8444-444444444444'
        ]
      end

      let(:reader) do
        build(
          :reader,
          email: 'borrow@example.com',
          current_borrowed_book_ids: borrowed_ids
        )
      end

      it 'is invalid when there are more than three ids' do
        expect(reader).not_to be_valid
        expect(reader.errors[:current_borrowed_book_ids]).to include('cannot have more than 3 items')
      end
    end
  end
end
