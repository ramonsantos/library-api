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

    context 'when the reader is deactivated' do
      let(:reader) { create(:reader, deactivated_at: Time.current) }

      it 'allows blank cpf' do
        expect { reader.update!(cpf: nil) }.not_to raise_error
      end
    end
  end

  context 'when deactivate!' do
    let(:reader) { create(:reader) }
    let(:frozen_time) { Time.zone.parse('2026-05-31 19:21:36') }

    before { Timecop.freeze(frozen_time) }

    context 'when success' do
      before do
        allow(DeactivateReaderJob).to receive(:perform_later).with(reader.id)
      end

      it 'sets deactivated_at and enqueues cleanup job' do
        expect { reader.deactivate! }.to change { reader.reload.deactivated_at }.from(nil).to(frozen_time)

        expect(DeactivateReaderJob).to have_received(:perform_later).with(reader.id).once
      end
    end

    context 'when the reader was already deactivated' do
      before { reader.update!(deactivated_at: Time.current) }

      it 'raises a validation error' do
        expect { reader.deactivate! }.to raise_error(ActiveRecord::RecordInvalid) do |error|
          expect(error.record.errors.of_kind?(:deactivated_at, :already_deactivated)).to be(true)
        end
      end
    end
  end
end
