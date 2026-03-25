# frozen_string_literal: true

require_relative '../lib/reconciled_event_detector'

RSpec.describe ReconciledEventDetector do
  let(:indexed_events) do
    {
      'evt_1d7065ee' => { id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
      'evt_0b55cbdc' => { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
      'evt_c26717ed' => { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 },
      'evt_f80aaeb0' => { id: 'evt_f80aaeb0', type: 'deposit',    amount: 9908 }, # duplicate, no txn
      'evt_85252717' => { id: 'evt_85252717', type: 'withdrawal', amount: 1028 }  # missing txn
    }
  end

  let(:indexed_txns) do
    {
      'evt_1d7065ee' => { id: 'txn_7928c0e2', reference_id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
      'evt_0b55cbdc' => { id: 'txn_0ac1bde9', reference_id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
      'evt_c26717ed' => { id: 'txn_efb59262', reference_id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 },
      'evt_bogus'    => { id: 'txn_87741495', reference_id: 'evt_bogus',    type: 'withdrawal', amount: 1028 }
    }
  end

  subject(:reconciled_event_detector) { described_class.call(indexed_events: indexed_events, indexed_txns: indexed_txns) }

  describe '.call' do
    it 'returns only events that have a corresponding bank transaction' do
      expect(reconciled_event_detector).to contain_exactly(
        { id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
        { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
        { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 }
      )
    end
  end
end
