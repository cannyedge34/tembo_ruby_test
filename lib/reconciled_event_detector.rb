# frozen_string_literal: true

class ReconciledEventDetector
  # @param indexed_events [Hash] Events indexed by id
  # @param indexed_txns [Hash] Bank transactions indexed by reference_id
  # @return [Array<Hash>] Events that have a corresponding bank transaction
  def self.call(indexed_events:, indexed_txns:)
    # O(e) — iterate unique events, O(1) lookup per event against the txn hash.
    # .select filters the hash to only entries whose key exists in indexed_txns.
    # .values discards the keys, returning only the matched event objects.
    indexed_events
      .select { |event_id, _| indexed_txns.key?(event_id) }
      .values
  end
end

# output
[
  {
    id: "evt_1d7065ee",
    type: "deposit",
    user_id: "user_0003",
    amount: 4936,
    timestamp: "2024-01-01T00:00:00"
  },
  {
    id: "evt_0b55cbdc",
    type: "deposit", 
    user_id: "user_0010",
    amount: 9718,
    timestamp: "2024-01-01T00:01:00"
  },
  {
    id: "evt_c26717ed",
    type: "withdrawal",
    user_id: "user_0025",
    amount: 5150,
    timestamp: "2024-01-01T00:05:00"
  }
]