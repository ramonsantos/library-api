# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ListSortCriteriaService do
  subject(:result) { described_class.call(sort_param, allowed_fields: allowed_fields, default_order: default_order) }

  let(:allowed_fields) { ['name'] }
  let(:default_order) { { name: :asc } }

  context 'when sort is blank' do
    let(:sort_param) { nil }

    it 'returns the default order' do
      expect(result).to eq({ name: :asc })
    end
  end

  context 'when sorting ascending by name' do
    let(:sort_param) { 'name' }

    it 'returns name ascending' do
      expect(result).to eq({ name: :asc })
    end
  end

  context 'when sorting descending by name' do
    let(:sort_param) { '-name' }

    it 'returns name descending' do
      expect(result).to eq({ name: :desc })
    end
  end

  context 'when sort contains multiple tokens for the same field' do
    let(:sort_param) { 'name,-name' }

    it 'applies the last direction for the field' do
      expect(result).to eq({ name: :desc })
    end
  end

  context 'when sort tokens contain surrounding whitespace' do
    let(:sort_param) { ' name , -name ' }

    it 'ignores whitespace around tokens' do
      expect(result).to eq({ name: :desc })
    end
  end

  context 'when sort includes an unsupported field' do
    let(:sort_param) { 'code' }

    it 'raises a bad request error' do
      expect { result }.to raise_error(Errors::BadRequestError) do |error|
        expect(error.error_code).to eq(:invalid_sort_field)
        expect(error.parameter).to eq(:sort)
        expect(error.detail_value).to eq('code')
      end
    end
  end

  context 'when sort includes an unsupported field with descending prefix' do
    let(:sort_param) { '-nationality' }

    it 'raises a bad request error for the field without the prefix' do
      expect { result }.to raise_error(Errors::BadRequestError) do |error|
        expect(error.detail_value).to eq('nationality')
      end
    end
  end

  context 'when sort includes a supported field followed by an unsupported field' do
    let(:sort_param) { 'name,code' }

    it 'raises a bad request error for the unsupported field' do
      expect { result }.to raise_error(Errors::BadRequestError) do |error|
        expect(error.detail_value).to eq('code')
      end
    end
  end
end
