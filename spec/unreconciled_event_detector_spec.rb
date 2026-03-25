# frozen_string_literal: true

require_relative '../lib/unreconciled_event_detector'

RSpec.describe UnreconciledEventDetector do
  let(:indexed_events) do
    {
      'evt_1d7065ee' => { id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
      'evt_0b55cbdc' => { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
      'evt_c26717ed' => { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 },
      'evt_f80aaeb0' => { id: 'evt_f80aaeb0', type: 'deposit',    amount: 9908 },
      'evt_85252717' => { id: 'evt_85252717', type: 'withdrawal', amount: 1028 }
    }
  end

  let(:reconciled_events) do
    [
      { id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
      { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
      { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 }
    ]
  end

  subject(:unreconciled_event_detector) do
    described_class.call(indexed_events: indexed_events, reconciled_events: reconciled_events)
  end

  describe '.call' do
    context 'with events that have no matching bank transaction' do
      it 'returns the ids of unreconciled events' do
        expect(unreconciled_event_detector).to contain_exactly('evt_f80aaeb0', 'evt_85252717')
      end
    end

    context 'when all events are reconciled' do
      let(:reconciled_events) { indexed_events.values }

      it 'returns an empty array' do
        expect(unreconciled_event_detector).to be_empty
      end
    end
  end
end
