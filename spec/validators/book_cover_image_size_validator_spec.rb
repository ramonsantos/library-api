# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookCoverImageSizeValidator do
  subject(:validator) { described_class.new.validate(book) }

  let(:book) { create(:book) }

  context 'when cover_image is not attached' do
    it { expect(validator).to be_nil }
  end

  context 'when cover_image is attached' do
    before do
      book.cover_image.attach(
        io: Rails.root.join("spec/fixtures/files/#{file_name}").open,
        filename: file_name,
        content_type: content_type
      )
    end

    context 'when cover_image is within size limit' do
      let(:file_name) { 'test_cover.png' }
      let(:content_type) { 'image/png' }

      it { expect(validator).to be_nil }
    end

    context 'when cover_image is larger than 2 MB' do
      let(:file_name) { 'big_file.jpg' }
      let(:content_type) { 'image/jpeg' }

      it { expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_size)).to be(true) }
    end
  end
end
