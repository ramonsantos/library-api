# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Book, type: :model do
  context 'when associations' do
    it { is_expected.to belong_to(:category) }
    it { is_expected.to have_many(:book_authors).dependent(:delete_all) }
    it { is_expected.to have_many(:authors).through(:book_authors) }
    it { is_expected.to have_many(:book_copies).dependent(:restrict_with_error) }
  end

  context 'when validations' do
    context 'when presence' do
      it 'is invalid when it has no authors' do
        book = build(:book)
        book.authors = []

        expect(book).not_to be_valid
        expect(book.errors.full_messages).to include("Authors can't be blank")
      end

      it { is_expected.to validate_presence_of(:title) }
      it { is_expected.to validate_presence_of(:isbn) }
    end

    context 'when uniqueness' do
      subject { build(:book) }

      it { is_expected.to validate_uniqueness_of(:isbn) }
    end
  end
end
