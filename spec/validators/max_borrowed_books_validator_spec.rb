# frozen_string_literal: true

require 'rails_helper'

RSpec.describe MaxBorrowedBooksValidator do
  subject(:validator) { described_class.new.validate(reader) }

  let(:reader) { build(:reader, current_borrowed_book_copy_ids: borrowed_ids) }

  context 'when current_borrowed_book_copy_ids is blank' do
    let(:borrowed_ids) { [] }

    it { expect(validator).to be_nil }
  end

  context 'when current_borrowed_book_copy_ids is at the limit' do
    let(:borrowed_ids) do
      [
        '11111111-1111-4111-8111-111111111111',
        '22222222-2222-4222-8222-222222222222',
        '33333333-3333-4333-8333-333333333333'
      ]
    end

    it { expect(validator).to be_nil }
  end

  context 'when current_borrowed_book_copy_ids exceeds the limit' do
    let(:borrowed_ids) do
      [
        '11111111-1111-4111-8111-111111111111',
        '22222222-2222-4222-8222-222222222222',
        '33333333-3333-4333-8333-333333333333',
        '44444444-4444-4444-8444-444444444444'
      ]
    end

    before { validator }

    it { expect(reader.errors.of_kind?(:current_borrowed_book_copy_ids, :too_many_borrowed_books)).to be(true) }
  end
end
