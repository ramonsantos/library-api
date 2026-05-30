# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ListPaginationLinksService do
  subject(:result) { described_class.call(pagy, path, query_parameters) }

  let(:path) { '/admin/authors' }
  let(:query_parameters) { {} }
  let(:pagy) { Pagy::Offset.new(count: total_count, page: current_page, limit: limit) }

  let(:total_count) { 5 }
  let(:current_page) { 1 }
  let(:limit) { 20 }

  context 'when there are no query params' do
    let(:total_count) { 0 }

    let(:expected_result) do
      {
        first: { href: '/admin/authors?page[offset]=1&page[limit]=20' },
        last: { href: '/admin/authors?page[offset]=1&page[limit]=20' },
        next: nil,
        prev: nil
      }
    end

    it 'returns first and last links with default pagination and nil next and prev' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when on the first page with a custom limit' do
    let(:limit) { 3 }
    let(:query_parameters) { { 'page' => { 'offset' => '1', 'limit' => '3' } } }

    let(:expected_result) do
      {
        first: { href: '/admin/authors?page[offset]=1&page[limit]=3' },
        last: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
        next: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
        prev: nil
      }
    end

    it 'returns next link pointing to page 2 and nil prev' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when on the last page' do
    let(:limit) { 3 }
    let(:current_page) { 2 }
    let(:query_parameters) { { 'page' => { 'offset' => '2', 'limit' => '3' } } }

    let(:expected_result) do
      {
        first: { href: '/admin/authors?page[offset]=1&page[limit]=3' },
        last: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
        next: nil,
        prev: { href: '/admin/authors?page[offset]=1&page[limit]=3' }
      }
    end

    it 'returns prev link pointing to the previous page and nil next' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when on an out-of-range page' do
    let(:limit) { 3 }
    let(:current_page) { 3 }
    let(:query_parameters) { { 'page' => { 'offset' => '3', 'limit' => '3' } } }

    let(:expected_result) do
      {
        first: { href: '/admin/authors?page[offset]=1&page[limit]=3' },
        last: { href: '/admin/authors?page[offset]=2&page[limit]=3' },
        next: nil,
        prev: { href: '/admin/authors?page[offset]=2&page[limit]=3' }
      }
    end

    it 'returns prev link pointing to the last valid page' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when filter params are present' do
    let(:total_count) { 1 }
    let(:query_parameters) { { 'filter' => { 'name' => 'hug' } } }

    let(:expected_result) do
      {
        first: { href: '/admin/authors?filter[name]=hug&page[offset]=1&page[limit]=20' },
        last: { href: '/admin/authors?filter[name]=hug&page[offset]=1&page[limit]=20' },
        next: nil,
        prev: nil
      }
    end

    it 'preserves the filter in all hrefs' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when sort params are present' do
    let(:query_parameters) { { 'sort' => '-name' } }

    let(:expected_result) do
      {
        first: { href: '/admin/authors?sort=-name&page[offset]=1&page[limit]=20' },
        last: { href: '/admin/authors?sort=-name&page[offset]=1&page[limit]=20' },
        next: nil,
        prev: nil
      }
    end

    it 'preserves the sort in all hrefs' do
      expect(result).to eq(expected_result)
    end
  end

  context 'when filter, sort and page params are present' do
    let(:total_count) { 3 }
    let(:limit) { 2 }
    let(:current_page) { 2 }
    let(:query_parameters) do
      {
        'filter' => { 'name' => 'luc' },
        'sort' => '-name',
        'page' => { 'offset' => '2', 'limit' => '2' }
      }
    end

    let(:expected_result) do
      {
        first: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=1&page[limit]=2' },
        last: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=2&page[limit]=2' },
        next: nil,
        prev: { href: '/admin/authors?filter[name]=luc&sort=-name&page[offset]=1&page[limit]=2' }
      }
    end

    it 'preserves all non-page params in all hrefs' do
      expect(result).to eq(expected_result)
    end
  end
end
