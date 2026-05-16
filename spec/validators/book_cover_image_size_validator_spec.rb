# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookCoverImageSizeValidator do
  subject(:validate) { described_class.new.validate(book) }

  let(:book) { create(:book) }

  context 'when cover_image is not attached' do
    before { validate }

    it 'does not add errors' do
      expect(book.errors).to be_empty
    end
  end

  context 'when cover_image is within size limit' do
    before do
      book.cover_image.attach(
        io: Rails.root.join('spec/fixtures/files/test_cover.png').open,
        filename: 'cover.png',
        content_type: 'image/png'
      )

      validate
    end

    it 'does not add errors' do
      expect(book.errors).to be_empty
    end
  end

  context 'when cover_image is larger than 2 MB' do
    before do
      book.cover_image.attach(
        io: Rails.root.join('spec/fixtures/files/big_file.jpg').open,
        filename: 'cover.png',
        content_type: 'image/png'
      )

      validate
    end

    it 'adds invalid_cover_image_size error' do
      expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_size)).to be(true)
    end
  end
end
