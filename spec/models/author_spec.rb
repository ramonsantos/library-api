# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Author, type: :model do
  context 'when associations' do
    context 'when books' do
      it { is_expected.to have_many(:book_authors).dependent(:restrict_with_exception) }
      it { is_expected.to have_many(:books).through(:book_authors) }
    end
  end

  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:name) }
    end
  end

  context 'when scopes' do
    describe '.by_name_prefix_filter' do
      subject(:result) { described_class.by_name_prefix_filter(filter_term) }

      let!(:author_1) { create(:author, name: 'Maria Silva') }
      let!(:author_2) { create(:author, name: 'João Santos') }

      context 'when no filter term' do
        let(:expected_result) { [author_2, author_1] }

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
        let(:expected_result) { [author_1] }

        context 'when term matches the start of the name' do
          let(:filter_term) { 'mar' }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term is the full name' do
          let(:filter_term) { 'Maria' }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term matches no author' do
          let(:filter_term) { 'Ana' }
          let(:expected_result) { [] }

          it { expect(subject).to match_array(expected_result) }
        end
      end
    end
  end
end
