# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AdminUserRolesUniquenessValidator do
  subject(:validator) { described_class.new.validate(admin_user) }

  let(:admin_user) { build(:admin_user, roles: roles) }

  context 'when success' do
    context 'when roles contain unique values' do
      let(:roles) { ['library_manager', 'operator'] }

      it { expect(admin_user).to be_valid }
    end

    context 'when roles are empty' do
      let(:roles) { [] }

      it { expect(admin_user).to be_valid }
    end
  end

  context 'when error' do
    let(:roles) { ['operator', 'operator'] }

    it 'adds an error on roles' do
      expect(admin_user).not_to be_valid

      expect(admin_user.errors[:roles]).to include('contains duplicate values')
    end
  end
end
