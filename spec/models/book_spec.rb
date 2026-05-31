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

  context 'when scopes' do
    describe '.by_title_prefix_filter' do
      subject(:result) { described_class.by_title_prefix_filter(filter_term) }

      let(:category) { create(:category) }
      let(:author) { create(:author) }
      let!(:book_1) { create(:book, category: category, authors: [author], title: 'Dom Casmurro', isbn: '9780000000001') }
      let!(:book_2) { create(:book, category: category, authors: [author], title: 'Memórias Póstumas', isbn: '9780000000002') }

      context 'when no filter term' do
        let(:expected_result) { [book_1, book_2] }

        context 'when term is nil' do
          let(:filter_term) { nil }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term is blank' do
          let(:filter_term) { '   ' }

          it { expect(subject).to match_array(expected_result) }
        end
      end

      context 'when term is present' do
        let(:expected_result) { [book_1] }

        context 'when term matches the start of the title' do
          let(:filter_term) { 'dom' }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term is the full title' do
          let(:filter_term) { 'Dom Casmurro' }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term matches no book' do
          let(:filter_term) { 'Alienista' }
          let(:expected_result) { [] }

          it { expect(subject).to match_array(expected_result) }
        end
      end
    end

    describe '.by_isbn_filter' do
      subject(:result) { described_class.by_isbn_filter(filter_term) }

      let(:category) { create(:category) }
      let(:author) { create(:author) }
      let!(:book_1) { create(:book, category: category, authors: [author], title: 'Dom Casmurro', isbn: '9780000000001') }
      let!(:book_2) { create(:book, category: category, authors: [author], title: 'Memórias Póstumas', isbn: '9780000000002') }

      context 'when no filter term' do
        let(:expected_result) { [book_1, book_2] }

        context 'when term is nil' do
          let(:filter_term) { nil }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term is blank' do
          let(:filter_term) { '   ' }

          it { expect(subject).to match_array(expected_result) }
        end
      end

      context 'when term is present' do
        context 'when term matches exactly' do
          let(:filter_term) { '9780000000001' }
          let(:expected_result) { [book_1] }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term is a prefix of an isbn' do
          let(:filter_term) { '978000000000' }
          let(:expected_result) { [] }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term matches no book' do
          let(:filter_term) { '9780000000999' }
          let(:expected_result) { [] }

          it { expect(subject).to match_array(expected_result) }
        end
      end
    end
  end
end
