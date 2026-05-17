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
      it { is_expected.to validate_presence_of(:authors) }
      it { is_expected.to validate_presence_of(:title) }
      it { is_expected.to validate_presence_of(:isbn) }
    end

    context 'when uniqueness' do
      subject { build(:book) }

      it { is_expected.to validate_uniqueness_of(:isbn) }
    end

    context 'when custom validators' do
      let(:book) { create(:book) }

      before do
        book.cover_image.attach(
          io: Rails.root.join("spec/fixtures/files/#{file_name}").open,
          filename: file_name,
          content_type: content_type
        )
      end

      context 'when BookCoverImageContentTypeValidator' do
        context 'when cover_image is not PNG or JPEG' do
          let(:file_name) { 'tiny.gif' }
          let(:content_type) { 'image/gif' }

          it { expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_type)).to be(true) }
        end
      end

      context 'when BookCoverImageSizeValidator' do
        context 'when cover_image is larger than 2 MB' do
          let(:file_name) { 'big_file.jpg' }
          let(:content_type) { 'image/jpeg' }

          it { expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_size)).to be(true) }
        end
      end
    end
  end
end
