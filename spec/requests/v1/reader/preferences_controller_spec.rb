# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Reader::PreferencesController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:reader_user) }
  let(:reader) { user.reader }

  let(:params) do
    {
      data: {
        type: 'reader_preferences',
        attributes: attributes
      }
    }
  end

  describe 'PATCH /reader/preferences' do
    subject(:request) { patch(reader_preferences_path, headers: request_headers, params: params.to_json) }

    let(:request_headers) { headers }
    let(:attributes) { { set: set, unset: unset } }
    let(:set) { {} }
    let(:unset) { [] }

    context 'when success' do
      context 'when set adds a new key' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:set) { { 'font_size' => 'large' } }

        let(:fetch_preferences_proc) do
          proc { Reader.where(id: reader.id).pick(:preferences) }
        end

        let(:expected_body) do
          {
            data: {
              id: reader.id,
              type: 'reader_preferences',
              attributes: {
                preferences: {
                  theme: 'dark',
                  font_size: 'large'
                }
              }
            }
          }
        end

        before { reader }

        it 'merges the new key and returns the updated preferences' do
          expect { request }.to change(fetch_preferences_proc, :call).from({ 'theme' => 'dark' }).to({ 'theme' => 'dark', 'font_size' => 'large' })

          expect(response).to be_correct_response(:ok, expected_body)
          expect(response.headers['ETag']).to eq(%("#{reader.reload.updated_at.utc.iso8601(3)}"))
        end
      end

      context 'when set updates an existing key' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:set) { { 'theme' => 'light' } }

        let(:fetch_preferences_proc) do
          proc { Reader.where(id: reader.id).pick(:preferences) }
        end

        let(:expected_body) do
          {
            data: {
              id: reader.id,
              type: 'reader_preferences',
              attributes: {
                preferences: {
                  theme: 'light'
                }
              }
            }
          }
        end

        before { reader }

        it 'updates the key and returns the updated preferences' do
          expect { request }.to change(fetch_preferences_proc, :call).from({ 'theme' => 'dark' }).to({ 'theme' => 'light' })

          expect(response).to be_correct_response(:ok, expected_body)
        end
      end

      context 'when unset removes an existing key' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark', 'font_size' => 'large' }) } }
        let(:set) { {} }
        let(:unset) { ['theme'] }

        let(:fetch_preferences_proc) do
          proc { Reader.where(id: reader.id).pick(:preferences) }
        end

        let(:expected_body) do
          {
            data: {
              id: reader.id,
              type: 'reader_preferences',
              attributes: {
                preferences: {
                  font_size: 'large'
                }
              }
            }
          }
        end

        before { reader }

        it 'removes the key and returns the updated preferences' do
          expect { request }.to change(fetch_preferences_proc, :call)
            .from({ 'theme' => 'dark', 'font_size' => 'large' })
            .to({ 'font_size' => 'large' })

          expect(response).to be_correct_response(:ok, expected_body)
        end
      end

      context 'when unset targets a missing key' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:unset) { ['missing_key'] }

        let(:expected_body) do
          {
            data: {
              id: reader.id,
              type: 'reader_preferences',
              attributes: {
                preferences: {
                  theme: 'dark'
                }
              }
            }
          }
        end

        before { reader }

        it 'returns preferences unchanged' do
          request

          expect(response).to be_correct_response(:ok, expected_body)
        end
      end

      context 'when set and unset are applied together' do
        let(:reader) do
          user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark', 'deprecated_flag' => 'yes' }) }
        end
        let(:set) { { 'font_size' => 'large' } }
        let(:unset) { ['deprecated_flag'] }

        let(:expected_body) do
          {
            data: {
              id: reader.id,
              type: 'reader_preferences',
              attributes: {
                preferences: {
                  theme: 'dark',
                  font_size: 'large'
                }
              }
            }
          }
        end

        before { reader }

        it 'applies both operations in one request' do
          request

          expect(response).to be_correct_response(:ok, expected_body)
        end
      end

      context 'when sequential patches update different keys' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:first_attributes) { { set: { 'font_size' => 'large' } } }
        let(:second_attributes) { { set: { 'notifications' => 'enabled' } } }

        let(:first_params) do
          {
            data: {
              type: 'reader_preferences',
              attributes: first_attributes
            }
          }
        end

        let(:second_params) do
          {
            data: {
              type: 'reader_preferences',
              attributes: second_attributes
            }
          }
        end

        before do
          reader
          patch(reader_preferences_path, headers: headers, params: first_params.to_json)
          patch(reader_preferences_path, headers: headers, params: second_params.to_json)
        end

        it 'preserves both keys after atomic merges' do
          expect(reader.reload.preferences).to eq(
            'theme' => 'dark',
            'font_size' => 'large',
            'notifications' => 'enabled'
          )
        end
      end

      context 'when If-Match matches the previous response' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:set) { { 'theme' => 'light' } }
        let(:etag) { response.headers['ETag'] }

        let(:request_headers) do
          headers_authorization(
            v1_base_headers.merge('If-Match' => etag),
            user
          )
        end

        before do
          reader
          patch(reader_preferences_path, headers: headers, params: { data: { type: 'reader_preferences', attributes: { set: { 'font_size' => 'large' } } } }.to_json)
          etag
        end

        it 'applies the update' do
          request

          expect(response).to have_http_status(:ok)
          expect(reader.reload.preferences).to include('theme' => 'light', 'font_size' => 'large')
        end
      end

      context 'when If-Match is omitted after another update' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:set) { { 'theme' => 'light' } }

        before do
          reader
          Reader::UpdatePreferencesService.call(reader: reader, set: { 'font_size' => 'large' }, unset: [])
        end

        it 'still applies the merge' do
          request

          expect(response).to have_http_status(:ok)
          expect(reader.reload.preferences).to include('theme' => 'light', 'font_size' => 'large')
        end
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when Bad Request error' do
        let(:params) do
          {
            data: {
              type: 'reader_preferences',
              attributes: {}
            }
          }
        end

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "At least one of 'set' or 'unset' must be provided",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes' }
            }
          ]
        end

        before { request }

        it { expect(response).to be_correct_response(:bad_request, expected_body) }
      end

      context 'when Unauthorized error' do
        let(:headers) { v1_base_headers }
        let(:set) { { 'theme' => 'light' } }

        let(:expected_errors) do
          [
            {
              title: 'Unauthorized',
              detail: 'Invalid email or password',
              code: 'unauthorized',
              source: {}
            }
          ]
        end

        before { request }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:set) { { 'theme' => 'light' } }

        let(:expected_errors) do
          [
            {
              title: 'Reader deactivated',
              detail: 'This reader account has been deactivated',
              code: 'reader_deactivated',
              source: {}
            }
          ]
        end

        before do
          user.reader.update!(deactivated_at: Time.current)
          request
        end

        it { expect(response).to be_correct_response(:forbidden, expected_body) }
      end

      context 'when Conflict error' do
        let(:reader) { user.reader.tap { |record| record.update!(preferences: { 'theme' => 'dark' }) } }
        let(:set) { { 'theme' => 'light' } }

        let(:request_headers) do
          headers_authorization(
            v1_base_headers.merge('If-Match' => '"2000-01-01T00:00:00.000Z"'),
            user
          )
        end

        let(:expected_errors) do
          [
            {
              title: 'Preferences outdated',
              detail: 'Preferences were changed by another request; retry with the ETag from your last successful update',
              code: 'preferences_outdated',
              source: {}
            }
          ]
        end

        before { reader }

        it 'returns conflict' do
          request

          expect(response).to be_correct_response(:conflict, expected_body)
        end
      end

      context 'when Unprocessable Content error' do
        let(:set) { { 'theme' => 123 } }

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "The attribute 'set/theme' can't be blank",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes/set/theme' }
            }
          ]
        end

        before { request }

        it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
      end
    end
  end
end
