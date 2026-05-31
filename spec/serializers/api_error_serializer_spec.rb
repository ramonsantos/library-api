# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ApiErrorSerializer do
  subject(:serialized) { described_class.new(error, **options).to_h }

  let(:options) { {} }

  context 'when error is ActionController::ParameterMissing for data' do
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

    it 'returns the parameter missing payload' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is ActionController::ParameterMissing for attributes' do
    let(:error) { ActionController::ParameterMissing.new(:attributes) }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Attribute is required',
            detail: "The attribute 'attributes' can't be blank",
            code: 'attribute_blank',
            source: { pointer: '/data/attributes' }
          }
        ]
      }
    end

    it 'returns the attributes pointer' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is ActionController::ParameterMissing for relationships' do
    let(:error) { ActionController::ParameterMissing.new(:relationships) }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Attribute is required',
            detail: "The attribute 'relationships' can't be blank",
            code: 'attribute_blank',
            source: { pointer: '/data/relationships' }
          }
        ]
      }
    end

    it 'returns the relationships pointer' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is Errors::NotFoundError with id identifier' do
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

    it 'returns the not found payload' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is Errors::NotFoundError with email identifier' do
    let(:error) { Errors::NotFoundError.new('Reader not found', 'Reader', 'email') }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Resource not found',
            detail: 'The Reader with the given email was not found',
            code: 'resource_not_found',
            source: {}
          }
        ]
      }
    end

    it 'returns the not found payload with email identifier' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is ActiveRecord::DeleteRestrictionError' do
    let(:error) { ActiveRecord::DeleteRestrictionError.new }

    let(:options) { { resource_label: 'Author', dependent_label: 'books' } }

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

    it 'returns the delete restriction payload' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is Errors::BadRequestError with detail value' do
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

    it 'returns the bad request payload' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is Errors::BadRequestError without parameter' do
    let(:error) do
      Errors::BadRequestError.new(:invalid_sort_field).tap do |bad_request_error|
        bad_request_error.define_singleton_method(:attribute) { :sort }
      end
    end

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Invalid sort field',
            detail: "The sort field '%{field}' is not allowed",
            code: 'invalid_sort_field',
            source: { pointer: '/data/attributes/sort' }
          }
        ]
      }
    end

    it 'returns the bad request payload with attribute pointer' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error is Errors::BadRequestError without parameter or attribute' do
    let(:error) { Errors::BadRequestError.new(:empty_preference_operations) }

    let(:expected_body) do
      {
        errors: [
          {
            title: 'Attribute is required',
            detail: "At least one of 'set' or 'unset' must be provided",
            code: 'attribute_blank',
            source: { pointer: '/data/attributes/empty_preference_operations' }
          }
        ]
      }
    end

    it 'returns the bad request payload with error_code pointer' do
      expect(serialized).to eq(expected_body)
    end
  end

  context 'when error class is not handled' do
    let(:error) { StandardError.new('unexpected') }

    it 'raises ArgumentError' do
      expect { serialized }.to raise_error(ArgumentError, 'Unhandled error: StandardError')
    end
  end

  context 'when variant is record_invalid_duplicates_only_entries' do
    let(:options) { { variant: :record_invalid_duplicates_only_entries } }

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

    it 'returns conflict payload for duplicate resource only' do
      expect(serialized).to eq(expected_body)
    end
  end
end
