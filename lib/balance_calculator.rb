# frozen_string_literal: true

class BalanceCalculator
  # @param reconciled_events [Array<Hash>] Reconciled events (non-duplicate, with matching bank txn)
  # @return [Integer] Net balance: sum of deposits minus sum of withdrawals
  def self.call(reconciled_events:)
    deposits    = reconciled_events.select { |e| e[:type] == 'deposit' }.sum { |e| e[:amount] }
    withdrawals = reconciled_events.select { |e| e[:type] == 'withdrawal' }.sum { |e| e[:amount] }

    deposits - withdrawals
  end
end
