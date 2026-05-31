# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AdminUser, type: :model do
  context 'validations' do
    it { is_expected.to validate_presence_of(:email) }
    it { is_expected.to validate_presence_of(:password) }

    context 'when AdminUserRolesAllowedValuesValidator' do
      subject(:admin_user) { build(:admin_user, roles: roles) }

      context 'when roles contain an invalid value' do
        let(:roles) { ['library_manager', 'admin'] }

        it 'is invalid' do
          expect(admin_user).not_to be_valid
          expect(admin_user.errors[:roles]).to include('contains invalid values')
        end
      end
    end

    context 'when AdminUserRolesUniquenessValidator' do
      subject(:admin_user) { build(:admin_user, roles: roles) }

      context 'when roles contain duplicate values' do
        let(:roles) { ['operator', 'operator'] }

        it 'is invalid' do
          expect(admin_user).not_to be_valid
          expect(admin_user.errors[:roles]).to include('contains duplicate values')
        end
      end
    end
  end

  describe '#library_manager?' do
    subject(:admin_user) { build(:admin_user, roles: roles) }

    context 'when roles contain library_manager' do
      let(:roles) { ['library_manager'] }

      it 'returns true' do
        expect(admin_user.library_manager?).to be(true)
      end
    end

    context 'when roles do not contain library_manager' do
      let(:roles) { ['operator'] }

      it 'returns false' do
        expect(admin_user.library_manager?).to be(false)
      end
    end
  end

  describe '#operator?' do
    subject(:admin_user) { build(:admin_user, roles: roles) }

    context 'when roles contain operator' do
      let(:roles) { ['operator'] }

      it 'returns true' do
        expect(admin_user.operator?).to be(true)
      end
    end

    context 'when roles do not contain operator' do
      let(:roles) { ['library_manager'] }

      it 'returns false' do
        expect(admin_user.operator?).to be(false)
      end
    end
  end

  describe '#roles' do
    subject(:admin_user) { build(:admin_user, roles: roles) }

    context 'when roles contain library_manager and operator' do
      let(:roles) { ['library_manager', 'operator'] }

      it 'returns an array of roles' do
        expect(admin_user.roles).to eq(['library_manager', 'operator'])
      end
    end
  end
end
