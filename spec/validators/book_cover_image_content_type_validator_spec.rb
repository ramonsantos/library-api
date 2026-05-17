# frozen_string_literal: true

require 'rails_helper'

RSpec.describe BookCoverImageContentTypeValidator do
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

    context 'when cover_image is PNG' do
      let(:file_name) { 'test_cover.png' }
      let(:content_type) { 'image/png' }

      it { expect(validator).to be_nil }
    end

    context 'when cover_image is not PNG or JPEG' do
      let(:file_name) { 'tiny.gif' }
      let(:content_type) { 'image/gif' }

      it { expect(book.errors.of_kind?(:cover_image, :invalid_cover_image_type)).to be(true) }
    end
  end
end
