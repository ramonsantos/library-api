# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ReaderPreferencesUpdate do
  subject(:contract) { described_class.new(set: set, unset: unset) }

  let(:set) { {} }
  let(:unset) { [] }

  context 'when valid' do
    let(:set) { { 'theme' => 'dark' } }
    let(:unset) { ['font_size'] }

    it 'is valid' do
      expect(contract).to be_valid
    end
  end

  context 'when set key is blank' do
    let(:set) { { '' => 'dark' } }

    it 'is invalid' do
      expect(contract).not_to be_valid
      expect(contract.errors.of_kind?(:set__, :blank)).to be(true)
    end
  end

  context 'when set value is blank' do
    let(:set) { { 'theme' => '' } }

    it 'is invalid' do
      expect(contract).not_to be_valid
      expect(contract.errors.of_kind?(:set__theme, :blank)).to be(true)
    end
  end

  context 'when set value is not a string' do
    let(:set) { { 'theme' => 123 } }

    it 'is invalid' do
      expect(contract).not_to be_valid
      expect(contract.errors.of_kind?(:set__theme, :blank)).to be(true)
    end
  end

  context 'when unset entry is blank' do
    let(:unset) { [''] }

    it 'is invalid' do
      expect(contract).not_to be_valid
      expect(contract.errors.of_kind?(:unset, :blank)).to be(true)
    end
  end

  context 'when unset entry is not a string' do
    let(:unset) { [123] }

    it 'is invalid' do
      expect(contract).not_to be_valid
      expect(contract.errors.of_kind?(:unset, :blank)).to be(true)
    end
  end

  describe '#error_entries' do
    subject(:error_entries) { contract.error_entries }

    let(:set) { { 'theme' => '' } }

    let(:expected_entries) do
      [
        {
          title: 'Attribute is required',
          detail: "The attribute 'set/theme' can't be blank",
          code: 'attribute_blank',
          source: { pointer: '/data/attributes/set/theme' }
        }
      ]
    end

    it 'returns API error entries for validation failures' do
      contract.validate

      expect(error_entries).to eq(expected_entries)
    end
  end
end
