# frozen_string_literal: true

require 'json'
require_relative '../reconciler'

RSpec.describe Reconciler do
  let(:events) do
    JSON.parse(
      File.read(File.join(__dir__, 'fixtures/events.json')),
      symbolize_names: true
    )
  end

  let(:bank_txns) do
    JSON.parse(
      File.read(File.join(__dir__, 'fixtures/bank_txns.json')),
      symbolize_names: true
    )
  end

  subject(:reconciler) { described_class.build.run_report(events: events, bank_txns: bank_txns) }

  describe '#run_report' do
    context 'with duplicate events' do
      it 'detects duplicate event ids' do
        expect(reconciler[:duplicates]).to contain_exactly('evt_f80aaeb0')
      end
    end

    context 'with events missing a bank transaction' do
      it 'detects unreconciled events' do
        expect(reconciler[:missing_bank_txns]).to contain_exactly('evt_f80aaeb0', 'evt_85252717')
      end
    end

    context 'with orphaned bank transactions' do
      it 'detects bank transactions with no matching event' do
        expect(reconciler[:orphaned_bank_txns]).to contain_exactly('txn_87741495')
      end
    end

    context 'with a mix of reconciled deposits and withdrawals' do
      # reconciled: evt_1d7065ee +4936, evt_0b55cbdc +9718, evt_c26717ed -5150
      # ignored:    evt_f80aaeb0 (duplicate), evt_85252717 (missing txn)
      it 'calculates the net reconciled balance' do
        expect(reconciler[:final_reconciled_balance]).to eq(9504)
      end
    end
  end
end
