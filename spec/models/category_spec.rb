# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Category, type: :model do
  context 'when validations' do
    context 'when presence' do
      it { is_expected.to validate_presence_of(:name) }
      it { is_expected.to validate_presence_of(:code) }
    end

    context 'when uniqueness' do
      it { is_expected.to validate_uniqueness_of(:name) }
      it { is_expected.to validate_uniqueness_of(:code) }
    end
  end
end
