# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ListPaginationMetadataService do
  subject(:result) { described_class.call(pagy) }

  let(:pagy) { Pagy::Offset.new(count: total_count, page: current_page, limit: limit) }

  let(:total_count) { 5 }
  let(:current_page) { 1 }
  let(:limit) { 20 }

  context 'when there are no records' do
    let(:total_count) { 0 }

    let(:expected_result) do
      {
        total_count: 0,
        total_pages: 1,
        current_page_items: 0
      }
    end

    it 'returns zero counts with a single page' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when all records fit on one page' do
    let(:expected_result) do
      {
        total_count: 5,
        total_pages: 1,
        current_page_items: 5
      }
    end

    it 'returns the total count and current page items' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when on the first page with a custom limit' do
    let(:limit) { 3 }

    let(:expected_result) do
      {
        total_count: 5,
        total_pages: 2,
        current_page_items: 3
      }
    end

    it 'returns pagination metadata for the first page' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when on the last page' do
    let(:limit) { 3 }
    let(:current_page) { 2 }

    let(:expected_result) do
      {
        total_count: 5,
        total_pages: 2,
        current_page_items: 2
      }
    end

    it 'returns pagination metadata for the remaining items' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when on an out-of-range page' do
    let(:limit) { 3 }
    let(:current_page) { 3 }

    let(:expected_result) do
      {
        total_count: 5,
        total_pages: 2,
        current_page_items: 0
      }
    end

    it 'returns zero current page items' do
      expect(result).to eq(expected_result)
    end
  end
end
