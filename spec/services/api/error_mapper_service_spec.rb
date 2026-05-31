# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Api::ErrorMapperService do
  subject(:result) { described_class.call(error, context) }

  let(:context) { {} }

  context 'when error is ActionController::ParameterMissing' do
    let(:error) { ActionController::ParameterMissing.new(:data) }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Attribute is required',
            detail: "The attribute 'data' can't be blank",
            code: 'attribute_blank',
            source: { pointer: '/data' }
          }
        ]
      }
    end

    it 'returns bad request with parameter missing payload' do
      expect(result.fetch(:http_status)).to eq(:bad_request)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is Errors::NotFoundError' do
    let(:error) { Errors::NotFoundError.new('Book not found', 'Book', 'id') }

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

    it 'returns not found payload' do
      expect(result.fetch(:http_status)).to eq(:not_found)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is Errors::ForbiddenError' do
    let(:error) { Errors::ForbiddenError.new }

    let(:expected_body) do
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

    it 'returns forbidden payload' do
      expect(result.fetch(:http_status)).to eq(:forbidden)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is Errors::ConflictError' do
    let(:error) { Errors::ConflictError.new('duplicate', 'book') }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Resource already exists',
            detail: 'This Book already exists',
            code: 'resource_already_exists',
            source: {}
          }
        ]
      }
    end

    it 'returns conflict payload' do
      expect(result.fetch(:http_status)).to eq(:conflict)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::RecordInvalid with taken validation' do
    let(:category) { create(:category) }
    let(:duplicate) { build(:category, code: category.code, name: 'Outra') }

    let(:error) do
      duplicate.validate
      ActiveRecord::RecordInvalid.new(duplicate)
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Resource already exists',
            detail: 'This Category already exists',
            code: 'resource_already_exists',
            source: {}
          }
        ]
      }
    end

    it 'returns conflict payload for duplicate resource' do
      expect(result.fetch(:http_status)).to eq(:conflict)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::RecordInvalid with blank validation' do
    let(:category) { Category.new(code: 'historia', name: '') }

    let(:error) do
      category.validate
      ActiveRecord::RecordInvalid.new(category)
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Attribute is required',
            detail: "The attribute 'name' can't be blank",
            code: 'attribute_blank',
            source: { pointer: '/data/attributes/name' }
          }
        ]
      }
    end

    it 'returns unprocessable content with validation errors' do
      expect(result.fetch(:http_status)).to eq(:unprocessable_content)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::RecordInvalid with invalid cover image type' do
    let(:book) { create(:book) }

    let(:error) do
      book.cover_image.attach(
        io: Rails.root.join('spec/fixtures/files/tiny.gif').open,
        filename: 'tiny.gif',
        content_type: 'image/gif'
      )
      book.validate
      ActiveRecord::RecordInvalid.new(book)
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Unsupported media type',
            detail: 'The cover image must be a PNG or JPEG file.',
            code: 'invalid_cover_image_type',
            source: { pointer: '/data/attributes/cover_image' }
          }
        ]
      }
    end

    it 'returns unsupported media type payload' do
      expect(result.fetch(:http_status)).to eq(:unsupported_media_type)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::RecordInvalid with invalid cover image size' do
    let(:book) { create(:book) }

    let(:error) do
      book.cover_image.attach(
        io: Rails.root.join('spec/fixtures/files/big_file.jpg').open,
        filename: 'big_file.jpg',
        content_type: 'image/jpeg'
      )
      book.validate
      ActiveRecord::RecordInvalid.new(book)
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Cover image too large',
            detail: 'The cover image must be at most 2 MB.',
            code: 'invalid_cover_image_size',
            source: { pointer: '/data/attributes/cover_image' }
          }
        ]
      }
    end

    it 'returns content too large payload' do
      expect(result.fetch(:http_status)).to eq(:content_too_large)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is Errors::BadRequestError' do
    let(:error) { Errors::BadRequestError.new(:invalid_sort_field, :sort, 'code') }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Invalid sort field',
            detail: "The sort field 'code' is not allowed",
            code: 'invalid_sort_field',
            source: { parameter: 'sort' }
          }
        ]
      }
    end

    it 'returns bad request payload' do
      expect(result.fetch(:http_status)).to eq(:bad_request)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::DeleteRestrictionError' do
    let(:author) { create(:author) }

    let(:context) { { controller_name: 'authors' } }

    let(:error) do
      create(:book, authors: [author])

      author.destroy!
    rescue ActiveRecord::DeleteRestrictionError => error
      error
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Deletion not allowed',
            detail: 'This Author cannot be deleted while it has one or more books.',
            code: 'resource_has_dependent_records',
            source: {}
          }
        ]
      }
    end

    it 'returns unprocessable content with delete restriction payload' do
      expect(result.fetch(:http_status)).to eq(:unprocessable_content)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::DeleteRestrictionError for books' do
    let(:error) { ActiveRecord::DeleteRestrictionError.new }
    let(:context) { { controller_name: 'books' } }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Deletion not allowed',
            detail: 'This Book cannot be deleted while it has one or more book copies.',
            code: 'resource_has_dependent_records',
            source: {}
          }
        ]
      }
    end

    it 'returns delete restriction payload with book copies dependent label' do
      expect(result.fetch(:http_status)).to eq(:unprocessable_content)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::RecordNotUnique' do
    let(:error) { ActiveRecord::RecordNotUnique.new('duplicate key value violates unique constraint') }

    let(:context) { { controller_name: 'books' } }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Resource already exists',
            detail: 'This Book already exists',
            code: 'resource_already_exists',
            source: {}
          }
        ]
      }
    end

    it 'returns conflict payload using controller context' do
      expect(result.fetch(:http_status)).to eq(:conflict)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::RecordNotUnique for unmapped controller' do
    let(:error) { ActiveRecord::RecordNotUnique.new('duplicate key value violates unique constraint') }

    let(:context) { { controller_name: 'authors' } }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Resource already exists',
            detail: 'This Author already exists',
            code: 'resource_already_exists',
            source: {}
          }
        ]
      }
    end

    it 'returns conflict payload using singularized controller name' do
      expect(result.fetch(:http_status)).to eq(:conflict)
      expect(result.fetch(:body)).to eq(expected_body)
    end
  end

  context 'when error is unhandled' do
    let(:error) { StandardError.new('unexpected') }

    it 'raises ArgumentError' do
      expect { result }.to raise_error(ArgumentError, 'Unhandled error: StandardError')
    end
  end
end
