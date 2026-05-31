# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::ReadersController, type: :request do
  let(:headers) { headers_authorization(v1_base_headers, user) }
  let(:user) { create(:admin_user) }

  let(:forbidden_error_body) do
    {
      errors: [
        {
          title: 'Forbidden',
          detail: 'You are not allowed to perform this action',
          code: 'forbidden',
          source: {}
        }
      ]
    }
  end

  describe 'POST /admin/readers' do
    subject(:request) { post(admin_readers_path, headers: headers, params: params.to_json) }

    let(:params) do
      {
        data: {
          type: 'reader',
          attributes: attributes
        }
      }
    end

    context 'when success' do
      let(:card_number) { '550e8400-e29b-41d4-a716-446655440001' }

      let(:attributes) do
        {
          name: 'Maria Souza',
          email: 'maria.souza@example.com',
          cpf: '52998224725',
          card_number: card_number
        }
      end

      let(:expected_body) do
        {
          data: {
            id: Reader.pick(:id),
            type: 'reader',
            attributes: {
              name: 'Maria Souza',
              email: 'maria.souza@example.com',
              cpf: '52998224725',
              card_number: card_number,
              deactivated_at: nil
            }
          }
        }
      end

      it 'creates a new reader' do
        expect { request }.to change(Reader, :count).from(0).to(1)

        expect(response).to be_correct_response(:created, expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Bad Request" error' do
        let(:params) { { name: 'X' } }

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "The attribute 'data' can't be blank",
              code: 'attribute_blank',
              source: {
                pointer: '/data'
              }
            }
          ]
        end

        before { subject }

        it { expect(response).to be_correct_response(:bad_request, expected_body) }
      end

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }

        let(:attributes) do
          {
            name: 'Maria Souza',
            email: 'maria.souza@example.com',
            cpf: '52998224725',
            card_number: '550e8400-e29b-41d4-a716-446655440001'
          }
        end

        let(:expected_body) do
          {
            errors: [
              {
                title: 'Unauthorized',
                detail: 'Invalid email or password',
                code: 'unauthorized',
                source: {}
              }
            ]
          }
        end

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :library_manager) }

        let(:attributes) do
          {
            name: 'Maria Souza',
            email: 'maria.souza@example.com',
            cpf: '52998224725',
            card_number: '550e8400-e29b-41d4-a716-446655440001'
          }
        end

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when "Conflict" error' do
        let(:existing_reader) { create(:reader, email: 'taken@example.com') }

        let(:attributes) do
          {
            name: 'Outro Nome',
            email: existing_reader.email,
            cpf: '52998224725',
            card_number: '550e8400-e29b-41d4-a716-446655440099'
          }
        end

        let(:expected_errors) do
          [
            {
              title: 'Resource already exists',
              detail: 'This Reader already exists',
              code: 'resource_already_exists',
              source: {}
            }
          ]
        end

        before do
          existing_reader
          subject
        end

        it { expect(response).to be_correct_response(:conflict, expected_body) }
      end

      context 'when "Unprocessable Content" error' do
        let(:attributes) do
          {
            name: '',
            email: 'valid@example.com',
            cpf: '52998224725',
            card_number: '550e8400-e29b-41d4-a716-446655440002'
          }
        end

        let(:expected_errors) do
          [
            {
              title: 'Attribute is required',
              detail: "The attribute 'name' can't be blank",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes/name' }
            }
          ]
        end

        before { subject }

        it 'returns a 422 status code' do
          expect(response).to have_http_status(:unprocessable_content)
          expect(parsed_response[:errors]).to eq(expected_errors)
        end
      end
    end
  end

  describe 'PATCH /admin/readers/:id/deactivate' do
    subject(:request) { patch(deactivate_admin_reader_path(reader_id), headers: headers) }

    let(:user) { create(:admin_user, :operator) }
    let(:reader) { create(:reader) }
    let(:reader_id) { reader.id }
    let(:frozen_time) { Time.zone.parse('2026-05-31 19:21:36') }
    let(:fetch_deactivated_at_proc) { proc { Reader.find(reader_id).deactivated_at } }

    context 'when success' do
      let(:book_copy) { create(:book_copy) }

      let(:expected_body) do
        {
          data: {
            id: reader.id,
            type: 'reader',
            attributes: {
              name: reader.name,
              email: reader.email,
              cpf: reader.cpf,
              card_number: reader.card_number,
              deactivated_at: '2026-05-31T19:21:36.000Z'
            }
          }
        }
      end

      before do
        Timecop.freeze(frozen_time)
        allow(DeactivateReaderJob).to receive(:perform_later).with(reader.id)
      end

      it 'deactivates the reader and enqueues cleanup job' do
        expect { request }.to change(fetch_deactivated_at_proc, :call).from(nil).to(frozen_time)

        expect(DeactivateReaderJob).to have_received(:perform_later).with(reader.id).once
        expect(response).to be_correct_response(:accepted, expected_body)
      end
    end

    context 'when error' do
      let(:expected_body) { { errors: expected_errors } }

      context 'when "Unauthorized" error' do
        let(:headers) { v1_base_headers }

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

        before { subject }

        it { expect(response).to be_correct_response(:unauthorized, expected_body) }
      end

      context 'when Forbidden error' do
        let(:user) { create(:admin_user, :library_manager) }

        before { subject }

        it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
      end

      context 'when "Not Found" error' do
        let(:reader_id) { '00000000-0000-0000-0000-000000000000' }

        let(:expected_errors) do
          [
            {
              title: 'Resource not found',
              detail: 'The Reader with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        end

        before { subject }

        it { expect(response).to be_correct_response(:not_found, expected_body) }
      end

      context 'when Unprocessable Content error' do
        let(:expected_errors) do
          [
            {
              title: 'Reader already deactivated',
              detail: 'This reader has already been deactivated',
              code: 'already_deactivated',
              source: { pointer: '/data/attributes/deactivated_at' }
            }
          ]
        end

        before do
          reader.update!(deactivated_at: Time.current)
          subject
        end

        it { expect(response).to be_correct_response(:unprocessable_content, expected_body) }
      end
    end
  end
end
