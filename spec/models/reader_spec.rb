# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Reader, type: :model do
  context 'when associations' do
    it { is_expected.to have_one(:reader_user).dependent(:destroy) }
    it { is_expected.to have_many(:loans).dependent(:restrict_with_exception) }
  end

  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_presence_of(:email) }
      it { is_expected.to validate_presence_of(:cpf) }
      it { is_expected.to validate_presence_of(:card_number) }
    end

    context 'when uniqueness' do
      subject { build(:reader) }

      it { is_expected.to validate_uniqueness_of(:email) }
      it { is_expected.to validate_uniqueness_of(:cpf).case_insensitive }
      it { is_expected.to validate_uniqueness_of(:card_number).case_insensitive }
    end
  end
end
