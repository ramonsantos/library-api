# frozen_string_literal: true

class Reader::BookSerializer
  include JSONAPI::Serializer

  attributes(:title, :isbn, :description, :details)

  attribute :cover_image_url do |book|
    next unless book.cover_image.attached?

    Rails.application.routes.url_helpers.rails_blob_url(book.cover_image, only_path: false)
  end

  has_one :category
  has_many :authors
end
