# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::AuthorSerializer, type: :serializer do
  subject(:serializer) { described_class.new(author) }

  let(:author) { create(:author) }

  let(:expected_hash) do
    {
      data: {
        id: author.id,
        type: :author,
        attributes: {
          name: 'Maria Silva',
          nationality: 'Brasileira',
          biography: 'Nascida em 1990, Maria Silva é uma escritora brasileira de história.'
        }
      }
    }
  end

  describe '#serializable_hash' do
    it { expect(serializer.serializable_hash).to eq(expected_hash) }
  end
end
