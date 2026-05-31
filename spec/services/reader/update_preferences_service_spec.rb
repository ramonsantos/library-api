# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Reader::UpdatePreferencesService do
  subject(:call_service) do
    described_class.call(
      reader: reader,
      set: set,
      unset: unset,
      if_match: if_match
    )
  end

  let(:reader) { create(:reader, preferences: { 'theme' => 'dark' }) }
  let(:set) { {} }
  let(:unset) { [] }
  let(:if_match) { nil }

  context 'when success' do
    context 'when set is ActionController::Parameters' do
      let(:set) { ActionController::Parameters.new('font_size' => 'large') }

      it 'merges the new key into preferences' do
        call_service

        expect(reader.reload.preferences).to eq('theme' => 'dark', 'font_size' => 'large')
      end
    end

    context 'when set adds a new key' do
      let(:set) { { 'font_size' => 'large' } }

      it 'merges the new key into preferences' do
        call_service

        expect(reader.reload.preferences).to eq('theme' => 'dark', 'font_size' => 'large')
      end
    end

    context 'when set updates an existing key' do
      let(:set) { { 'theme' => 'light' } }

      it 'updates the key value' do
        call_service

        expect(reader.reload.preferences).to eq('theme' => 'light')
      end
    end

    context 'when unset removes an existing key' do
      let(:unset) { ['theme'] }

      it 'removes the key from preferences' do
        call_service

        expect(reader.reload.preferences).to eq({})
      end
    end

    context 'when unset targets a missing key' do
      let(:unset) { ['missing_key'] }

      it 'leaves preferences unchanged' do
        call_service

        expect(reader.reload.preferences).to eq('theme' => 'dark')
      end
    end

    context 'when set and unset are applied together' do
      let(:reader) { create(:reader, preferences: { 'theme' => 'dark', 'deprecated_flag' => 'yes' }) }
      let(:set) { { 'font_size' => 'large' } }
      let(:unset) { ['deprecated_flag'] }

      it 'applies both operations atomically' do
        call_service

        expect(reader.reload.preferences).to eq('theme' => 'dark', 'font_size' => 'large')
      end
    end

    context 'when If-Match matches the current updated_at' do
      let(:set) { { 'theme' => 'light' } }
      let(:if_match) { %("#{reader.reload.updated_at.utc.iso8601(3)}") }

      it 'applies the update' do
        call_service

        expect(reader.reload.preferences).to eq('theme' => 'light')
      end
    end
  end

  context 'when error' do
    context 'when set and unset are both empty' do
      it 'raises BadRequestError' do
        expect { call_service }.to raise_error(Errors::BadRequestError) do |error|
          expect(error.error_code).to eq(:empty_preference_operations)
          expect(error.attribute).to eq(:attributes)
        end
      end
    end

    context 'when set value is blank' do
      let(:set) { { 'theme' => '' } }

      it 'raises UnprocessableEntityError' do
        expect { call_service }.to raise_error(Errors::UnprocessableEntityError) do |error|
          expect(error.entries.first).to include(
            code: 'attribute_blank',
            source: { pointer: '/data/attributes/set/theme' }
          )
        end
      end
    end

    context 'when set value is not a string' do
      let(:set) { { 'theme' => 123 } }

      it 'raises UnprocessableEntityError' do
        expect { call_service }.to raise_error(Errors::UnprocessableEntityError) do |error|
          expect(error.entries.first).to include(
            code: 'attribute_blank',
            source: { pointer: '/data/attributes/set/theme' }
          )
        end
      end
    end

    context 'when unset entry is blank' do
      let(:unset) { [''] }

      it 'raises UnprocessableEntityError' do
        expect { call_service }.to raise_error(Errors::UnprocessableEntityError) do |error|
          expect(error.entries.first).to include(
            code: 'attribute_blank',
            source: { pointer: '/data/attributes/unset' }
          )
        end
      end
    end

    context 'when If-Match is stale' do
      let(:set) { { 'theme' => 'light' } }
      let(:if_match) { '"2000-01-01T00:00:00.000Z"' }

      it 'raises ConflictError' do
        expect { call_service }.to raise_error(Errors::ConflictError) do |error|
          expect(error.reason).to eq(:preferences_outdated)
        end
      end
    end
  end
end
