# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Book, type: :model do
  context 'when associations' do
    it { is_expected.to belong_to(:category) }
    it { is_expected.to have_many(:book_authors).dependent(:destroy) }
    it { is_expected.to have_many(:authors).through(:book_authors) }
  end

  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:title) }
      it { is_expected.to validate_presence_of(:isbn) }
    end

    context 'when uniqueness' do
      subject { build(:book) }

      it { is_expected.to validate_uniqueness_of(:isbn) }
    end
  end
end
