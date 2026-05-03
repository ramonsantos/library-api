# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Category, type: :model do
  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_presence_of(:code) }
    end

    context 'when uniqueness' do
      it { is_expected.to validate_uniqueness_of(:name) }
      it { is_expected.to validate_uniqueness_of(:code) }
    end
  end

  context 'when scopes' do
    describe '.by_name_prefix_filter' do
      subject(:result) { described_class.by_name_prefix_filter(filter_term) }

      let!(:history_category) { create(:category, name: 'História', code: 'historia') }
      let!(:geography_category) { create(:category, name: 'Geografia', code: 'geografia') }

      context 'when no filter term' do
        let(:expected_result) { [geography_category, history_category] }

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
        let(:expected_result) { [history_category] }

        context 'when term matches the start of the name' do
          let(:filter_term) { 'hist' }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term is the full name' do
          let(:filter_term) { 'História' }

          it { expect(subject).to match_array(expected_result) }
        end

        context 'when term matches no category' do
          let(:filter_term) { 'Química' }
          let(:expected_result) { [] }

          it { expect(subject).to match_array(expected_result) }
        end
      end
    end

    describe '.ordered_by_name' do
      subject(:result) { described_class.ordered_by_name }

      let!(:geography_category) { create(:category, name: 'Geografia', code: 'geografia') }
      let!(:history_category) { create(:category, name: 'História', code: 'historia') }

      it { expect(subject).to eq([geography_category, history_category]) }
    end
  end
end
