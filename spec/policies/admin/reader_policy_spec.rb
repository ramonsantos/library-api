# frozen_string_literal: true

require 'rails_helper'

RSpec.describe Admin::ReaderPolicy, type: :policy do
  subject { described_class }

  permissions(:create?) do
    let(:user) { build(:admin_user, role) }

    context 'when user is operator' do
      let(:role) { :operator }

      it 'grants access' do
        expect(subject).to permit(user)
      end
    end

    context 'when user is not operator' do
      let(:role) { :library_manager }

      it 'denies access' do
        expect(subject).not_to permit(user)
      end
    end
  end

  permissions(:deactivate?) do
    let(:user) { build(:admin_user, role) }

    context 'when user is operator' do
      let(:role) { :operator }

      it 'grants access' do
        expect(subject).to permit(user)
      end
    end

    context 'when user is not operator' do
      let(:role) { :library_manager }

      it 'denies access' do
        expect(subject).not_to permit(user)
      end
    end
  end
end
