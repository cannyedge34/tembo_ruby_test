# frozen_string_literal: true

require_relative '../lib/balance_calculator'

RSpec.describe BalanceCalculator do
  describe '.call' do
    context 'with a mix of deposits and withdrawals' do
      subject(:balance_calculator) do
        described_class.call(reconciled_events: [
                               { id: 'evt_1d7065ee', type: 'deposit', amount: 4936 },
                               { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
                               { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 }
                             ])
      end

      it 'returns the net balance' do
        # 4936 + 9718 - 5150 = 9504
        expect(balance_calculator).to eq(9504)
      end
    end

    context 'with no matched events' do
      subject(:balance_calculator) { described_class.call(reconciled_events: []) }

      it 'returns zero' do
        expect(balance_calculator).to eq(0)
      end
    end

    context 'when withdrawals exceed deposits' do
      subject(:balance_calculator) do
        described_class.call(reconciled_events: [
                               { id: 'evt_1', type: 'deposit', amount: 100 },
                               { id: 'evt_2', type: 'withdrawal', amount: 500 }
                             ])
      end

      it 'returns a negative balance' do
        expect(balance_calculator).to eq(-400)
      end
    end
  end
end
