# frozen_string_literal: true

class OrphanTransactionDetector
  # @param bank_txns [Array<Hash>] Raw bank transactions
  # @param indexed_events [Hash] Events indexed by id
  # @return [Array<String>] IDs of bank transactions whose reference_id has no matching event
  def self.call(bank_txns:, indexed_events:)
    # O(t) — one pass: reject matched txns (O(1) hash lookup), then extract ids.
    bank_txns
      .reject { |txn| indexed_events.key?(txn[:reference_id]) }
      .map { |txn| txn[:id] }
  end
end

# output
# [
#   "txn_87741495" because evt_bogus_0d6fc3 does not exist as a key in the hash indexed_events
# ]

# let(:indexed_events) do
#     {
#       'evt_1d7065ee' => { id: 'evt_1d7065ee', type: 'deposit',    amount: 4936 },
#       'evt_0b55cbdc' => { id: 'evt_0b55cbdc', type: 'deposit',    amount: 9718 },
#       'evt_c26717ed' => { id: 'evt_c26717ed', type: 'withdrawal', amount: 5150 }
#     }
#   end

#   let(:bank_txns) do
#     [
#       { id: 'txn_7928c0e2', reference_id: 'evt_1d7065ee',     type: 'deposit',    amount: 4936 },
#       { id: 'txn_0ac1bde9', reference_id: 'evt_0b55cbdc',     type: 'deposit',    amount: 9718 },
#       { id: 'txn_efb59262', reference_id: 'evt_c26717ed',     type: 'withdrawal', amount: 5150 },
#       { id: 'txn_87741495', reference_id: 'evt_bogus_0d6fc3', type: 'withdrawal', amount: 1028 } # orphan
#     ]
#   end