# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookCoverImageContentTypeValidator do
  subject(:validate) { described_class.new.validate(book) }

  let(:book) { create(:book) }

  context 'when cover_image is not attached' do
    before { validate }

    it 'does not add errors' do
      expect(book.errors).to be_empty
    end
  end

  context 'when cover_image is PNG' do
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

  context 'when cover_image is not PNG or JPEG' do
    before do
      book.cover_image.attach(
        io: Rails.root.join('spec/fixtures/files/tiny.gif').open,
        filename: 'x.gif',
        content_type: 'image/gif'
      )

      validate
    end

    it 'adds invalid_cover_image_type error' do
      expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_type)).to be(true)
    end
  end
end
