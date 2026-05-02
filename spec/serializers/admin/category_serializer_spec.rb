# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::CategorySerializer, type: :serializer do
  subject(:serializer) { described_class.new(category) }

  let(:category) { create(:category) }

  let(:expected_hash) do
    {
      data: {
        id: category.id,
        type: :category,
        attributes: {
          name: 'História',
          code: 'historia'
        }
      }
    }
  end

  describe '#serializable_hash' do
    it { expect(serializer.serializable_hash).to eq(expected_hash) }
  end
end
