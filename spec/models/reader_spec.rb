# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Reader, type: :model do
  context 'when associations' do
    it { is_expected.to have_one(:reader_user).dependent(:destroy) }
    it { is_expected.to have_many(:loans).dependent(:restrict_with_exception) }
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

    context 'when custom validators' do
      context 'when MaxBorrowedBooksValidator' do
        let(:reader) { build(:reader, current_borrowed_book_copy_ids: borrowed_ids) }

        let(:borrowed_ids) do
          [
            '11111111-1111-4111-8111-111111111111',
            '22222222-2222-4222-8222-222222222222',
            '33333333-3333-4333-8333-333333333333',
            '44444444-4444-4444-8444-444444444444'
          ]
        end

        before { reader.validate }

        it { expect(reader.errors.of_kind?(:current_borrowed_book_copy_ids, :too_many_borrowed_books)).to be(true) }
      end
    end

    context 'when database check constraint' do
      let(:reader) { create(:reader) }

      let(:borrowed_ids) do
        Array.new(4) { SecureRandom.uuid }
      end

      it 'rejects more than three borrowed book copy ids' do
        expect do
          reader.update_columns(current_borrowed_book_copy_ids: borrowed_ids)
        end.to raise_error(ActiveRecord::StatementInvalid)
      end
    end
  end
end
