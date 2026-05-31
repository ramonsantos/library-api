# frozen_string_literal: true

require 'rails_helper'

RSpec.describe DeactivateReaderJob, type: :job do
  subject(:perform_job) { described_class.new.perform(reader.id) }

  let(:reader) { create(:reader, deactivated_at: Time.current) }
  let(:reader_user) { create(:reader_user, reader: reader) }

  context 'when the reader is deactivated with a reader user' do
    before { reader_user }

    it 'destroys the reader user and clears cpf' do
      expect { perform_job }.to change(ReaderUser, :count).by(-1)

      expect(reader.reload.cpf).to be_nil
    end
  end

  context 'when the reader is deactivated without a reader user' do
    it 'clears cpf' do
      perform_job

      expect(reader.reload.cpf).to be_nil
    end
  end

  context 'when the reader is still active' do
    let(:reader) { create(:reader) }

    before { reader_user }

    it 'does not change cpf or destroy the reader user' do
      expect { perform_job }.not_to change(ReaderUser, :count)

      expect(reader.reload.cpf).to eq('88073706032')
    end
  end
end
