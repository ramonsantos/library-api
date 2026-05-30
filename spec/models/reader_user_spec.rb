# frozen_string_literal: true

require 'rails_helper'

RSpec.describe ReaderUser, type: :model do
  context 'when associations' do
    it { is_expected.to belong_to(:reader).inverse_of(:reader_user) }
  end

  context 'validations' do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:password) }
  end
end
