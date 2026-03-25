# frozen_string_literal: true

require_relative '../lib/orphan_transaction_detector'

RSpec.describe OrphanTransactionDetector do
  let(:indexed_events) do
    {
      'evt_1d7065ee' => { id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
      'evt_0b55cbdc' => { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
      'evt_c26717ed' => { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 }
    }
  end

  let(:bank_txns) do
    [
      { id: 'txn_7928c0e2', reference_id: 'evt_1d7065ee',     type: 'deposit',    amount: 4936 },
      { id: 'txn_0ac1bde9', reference_id: 'evt_0b55cbdc',     type: 'deposit',    amount: 9718 },
      { id: 'txn_efb59262', reference_id: 'evt_c26717ed',     type: 'withdrawal', amount: 5150 },
      { id: 'txn_87741495', reference_id: 'evt_bogus_0d6fc3', type: 'withdrawal', amount: 1028 } # orphan
    ]
  end

  subject(:orphan_transaction_detector) do
    described_class.call(bank_txns: bank_txns, indexed_events: indexed_events)
  end

  describe '.call' do
    it 'returns ids of bank transactions whose reference_id does not match any event' do
      expect(orphan_transaction_detector).to contain_exactly('txn_87741495')
    end

    it 'returns an empty array when all transactions reference valid events' do
      valid_txns = bank_txns.reject { |t| t[:id] == 'txn_87741495' }
      result = described_class.call(bank_txns: valid_txns, indexed_events: indexed_events)
      expect(result).to be_empty
    end
  end
end
