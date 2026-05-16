# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::BookSerializer, type: :serializer do
  subject(:serializer) { described_class.new(book) }

  let(:category) { create(:category) }
  let(:author_1) { create(:author, name: 'Autor A') }
  let(:author_2) { create(:author, name: 'Autor B') }

  let(:book) do
    create(
      :book,
      category: category,
      title: 'Memórias Póstumas',
      isbn: '9780000000001',
      description: 'Obra de Machado de Assis.',
      details: { 'pages' => 200 },
      authors: [author_1, author_2]
    )
  end

  let(:expected_cover_url) do
    Rails.application.routes.url_helpers.rails_blob_url(book.reload.cover_image, only_path: false)
  end

  let(:expected_hash) do
    {
      data: {
        id: book.id,
        type: :book,
        attributes: {
          title: 'Memórias Póstumas',
          isbn: '9780000000001',
          description: 'Obra de Machado de Assis.',
          details: { 'pages' => 200 },
          cover_image_url: expected_cover_url
        },
        relationships: {
          category: {
            data: {
              id: category.id,
              type: :category
            }
          },
          authors: {
            data: [
              {
                id: author_1.id,
                type: :author
              },
              {
                id: author_2.id,
                type: :author
              }
            ]
          }
        }
      }
    }
  end

  before do
    book.cover_image.attach(
      io: Rails.root.join('spec/fixtures/files/test_cover.png').open,
      filename: 'cover.png',
      content_type: 'image/png'
    )
    book.save!
  end

  describe '#serializable_hash' do
    it { expect(serializer.serializable_hash).to eq(expected_hash) }
  end
end
