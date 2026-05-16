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

    context 'when cover_image is PNG' do
      let(:book) { create(:book) }

      before do
        book.cover_image.attach(
          io: Rails.root.join('spec/fixtures/files/test_cover.png').open,
          filename: 'cover.png',
          content_type: 'image/png'
        )
      end

      it 'is valid' do
        expect(book).to be_valid
      end
    end

    context 'when cover_image is not PNG or JPEG' do
      let(:book) { create(:book) }

      before do
        book.cover_image.attach(
          io: Rails.root.join('spec/fixtures/files/tiny.gif').open,
          filename: 'x.gif',
          content_type: 'image/gif'
        )
      end

      it 'is not valid' do
        expect(book).not_to be_valid
        expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_type)).to be(true)
      end
    end

    context 'when cover_image is larger than 2 MB' do
      let(:book) { create(:book) }

      before do
        book.cover_image.attach(
          io: StringIO.new('b' * (3 * 1024 * 1024)),
          filename: 'huge.jpg',
          content_type: 'image/jpeg'
        )
      end

      it 'is not valid' do
        expect(book).not_to be_valid
        expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_size)).to be(true)
      end
    end
  end
end
