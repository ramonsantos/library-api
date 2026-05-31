# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::ReaderSerializer, type: :serializer do
  subject(:serializer) { described_class.new(reader) }

  let(:reader) do
    create(
      :reader,
      name: 'João da Silva',
      email: 'joao.silva@example.com',
      cpf: '88073706032',
      card_number: '550e8400-e29b-41d4-a716-446655440000'
    )
  end

  let(:expected_hash) do
    {
      data: {
        id: reader.id,
        type: :reader,
        attributes: {
          name: 'João da Silva',
          email: 'joao.silva@example.com',
          cpf: '88073706032',
          card_number: '550e8400-e29b-41d4-a716-446655440000',
          deactivated_at: nil
        }
      }
    }
  end

  describe '#serializable_hash' do
    it { expect(serializer.serializable_hash).to eq(expected_hash) }
  end
end
