# frozen_string_literal: true

require 'rails_helper'

RSpec.describe V1::Admin::BookCoversController, type: :request do
  include Rails.application.routes.url_helpers

  subject(:request) do
    put(admin_book_cover_path(book_id), headers: multipart_headers, params: { cover: cover_file })
  end

  let(:user) { create(:admin_user) }
  let(:multipart_headers) { headers_authorization({ 'X-Version' => 'v1' }, user) }
  let(:book) { create(:book) }
  let(:book_id) { book.id }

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

  context 'when success' do
    let(:cover_file) do
      Rack::Test::UploadedFile.new(
        Rails.root.join('spec/fixtures/files/test_cover.png'),
        'image/png'
      )
    end

    it 'attaches the cover image and returns the book' do
      expect { request }.to change { book.reload.cover_image.attached? }.from(false).to(true)

      expect(response).to have_http_status(:ok)

      body = parsed_response
      expect(body[:data][:id]).to eq(book_id)
      expect(body[:data][:type]).to eq('book')
      expect(body[:data][:attributes][:title]).to eq(book.title)
      expect(body[:data][:attributes][:isbn]).to eq(book.isbn)
      expect(body[:data][:attributes][:description]).to eq(book.description)
      expect(body[:data][:attributes][:details]).to eq(book.details.deep_symbolize_keys)
      expect(body[:data][:attributes][:cover_image_url]).to eq(
        rails_blob_url(book.reload.cover_image, only_path: false)
      )
      expect(body[:data][:relationships][:category]).to eq(
        data: { type: 'category', id: book.category_id }
      )
      expect(body[:data][:relationships][:authors][:data]).to match_array(
        book.authors.map { |a| { type: 'author', id: a.id } }
      )
    end
  end

  context 'when error' do
    context 'when cover file type is not allowed' do
      let(:cover_file) do
        Rack::Test::UploadedFile.new(
          Rails.root.join('spec/fixtures/files/tiny.gif'),
          'image/gif'
        )
      end

      let(:expected_errors) do
        [
          {
            title: 'Unsupported media type',
            detail: 'The cover image must be a PNG or JPEG file.',
            code: 'invalid_cover_image_type',
            source: { pointer: '/data/attributes/cover_image' }
          }
        ]
      end

      it 'returns unsupported media type' do
        request

        expect(response).to have_http_status(:unsupported_media_type)
        expect(parsed_response[:errors]).to eq(expected_errors)
      end
    end

    context 'when cover file exceeds 2 MB' do
      let(:cover_file) do
        Rack::Test::UploadedFile.new(
          Rails.root.join('spec/fixtures/files/big_file.jpg'),
          'image/jpeg'
        )
      end

      let(:expected_errors) do
        [
          {
            title: 'Cover image too large',
            detail: 'The cover image must be at most 2 MB.',
            code: 'invalid_cover_image_size',
            source: { pointer: '/data/attributes/cover_image' }
          }
        ]
      end

      it 'returns payload too large' do
        request

        expect(response).to have_http_status(:content_too_large)
        expect(parsed_response[:errors]).to eq(expected_errors)
      end
    end

    context 'when book does not exist' do
      let(:book_id) { '00000000-0000-0000-0000-000000000000' }

      let(:cover_file) do
        Rack::Test::UploadedFile.new(
          Rails.root.join('spec/fixtures/files/test_cover.png'),
          'image/png'
        )
      end

      let(:expected_body) do
        {
          errors: [
            {
              title: 'Resource not found',
              detail: 'The Book with the given id was not found',
              code: 'resource_not_found',
              source: {}
            }
          ]
        }
      end

      before { request }

      it { expect(response).to be_correct_response(:not_found, expected_body) }
    end

    context 'when cover param is missing' do
      subject(:request) do
        put(admin_book_cover_path(book_id), headers: multipart_headers, params: {})
      end

      let(:expected_body) do
        {
          errors: [
            {
              title: 'Attribute is required',
              detail: "The attribute 'cover' can't be blank",
              code: 'attribute_blank',
              source: { pointer: '/data/attributes/cover' }
            }
          ]
        }
      end

      before { request }

      it { expect(response).to be_correct_response(:bad_request, expected_body) }
    end

    context 'when unauthorized' do
      let(:multipart_headers) { { 'X-Version' => 'v1' } }

      let(:cover_file) do
        Rack::Test::UploadedFile.new(
          Rails.root.join('spec/fixtures/files/test_cover.png'),
          'image/png'
        )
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

      before { request }

      it { expect(response).to be_correct_response(:unauthorized, expected_body) }
    end

    context 'when Forbidden error' do
      let(:user) { create(:admin_user, :operator) }

      let(:cover_file) do
        Rack::Test::UploadedFile.new(
          Rails.root.join('spec/fixtures/files/test_cover.png'),
          'image/png'
        )
      end

      before { request }

      it { expect(response).to be_correct_response(:forbidden, forbidden_error_body) }
    end
  end
end
