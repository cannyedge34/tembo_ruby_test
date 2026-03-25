# frozen_string_literal: true

require_relative 'lib/index_builder'
require_relative 'lib/reconciled_event_detector'
require_relative 'lib/unreconciled_event_detector'
require_relative 'lib/orphan_transaction_detector'
require_relative 'lib/balance_calculator'

class Reconciler
  def self.build
    new(
      indexer: IndexBuilder,
      reconciled_event_detector: ReconciledEventDetector,
      unreconciled_event_detector: UnreconciledEventDetector,
      orphan_transaction_detector: OrphanTransactionDetector,
      balance_calculator: BalanceCalculator
    )
  end

  def initialize(indexer:, reconciled_event_detector:, unreconciled_event_detector:,
                 orphan_transaction_detector:, balance_calculator:)
    @indexer                           = indexer
    @reconciled_event_detector                     = reconciled_event_detector
    @unreconciled_event_detector = unreconciled_event_detector
    @orphan_transaction_detector       = orphan_transaction_detector
    @balance_calculator                = balance_calculator
  end

  # imho, events and bank_txns are passed here rather than in the initializer because
  # initializers should be fast and safe — they must not perform I/O, heavy computation,
  # or hold mutable, non-primitive data. Keeping them out of the constructor also allows
  # this instance to be reused across multiple invocations.
  def run_report(events:, bank_txns:)
    indexed_events = indexer.(collection: events, key: :id)
    indexed_txns   = indexer.(collection: bank_txns, key: :reference_id)

    reconciled_events = reconciled_event_detector.(indexed_events: indexed_events[:indexed], indexed_txns: indexed_txns[:indexed])

    {
      duplicates: indexed_events[:duplicates],
      missing_bank_txns: unreconciled_event_detector.(indexed_events: indexed_events[:indexed], reconciled_events: reconciled_events),
      orphaned_bank_txns: orphan_transaction_detector.(bank_txns: bank_txns, indexed_events: indexed_events[:indexed]),
      final_reconciled_balance: balance_calculator.(reconciled_events: reconciled_events)
    }
  end

  private

  attr_reader :indexer, :reconciled_event_detector, :unreconciled_event_detector,
              :orphan_transaction_detector, :balance_calculator
end
