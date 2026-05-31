# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::BookPolicy, type: :policy do
  subject { described_class }

  permissions(:index?) do
    let(:user) { build(:admin_user, role) }

    context 'when user is library manager' do
      let(:role) { :library_manager }

      it 'grants access' do
        expect(subject).to permit(user)
      end
    end

    context 'when user is operator' do
      let(:role) { :operator }

      it 'grants access' do
        expect(subject).to permit(user)
      end
    end

    context 'when user is not library manager or operator' do
      let(:user) { build(:admin_user, :without_roles) }

      it 'denies access' do
        expect(subject).not_to permit(user)
      end
    end
  end

  permissions(:show?, :create?, :update?, :destroy?) do
    let(:user) { build(:admin_user, role) }

    context 'when user is library manager' do
      let(:role) { :library_manager }

      it 'grants access' do
        expect(subject).to permit(user)
      end
    end

    context 'when user is not library manager' do
      let(:role) { :operator }

      it 'denies access' do
        expect(subject).not_to permit(user)
      end
    end
  end
end
