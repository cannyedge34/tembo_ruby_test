# frozen_string_literal: true

class UnreconciledEventDetector
  # @param indexed_events [Hash] Events indexed by id
  # @param reconciled_events [Array<Hash>] Events that have a corresponding bank transaction
  # @return [Array<String>] IDs of events with no matching bank transaction
  def self.call(indexed_events:, reconciled_events:)
    # O(e) — array subtraction between all event ids and matched event ids
    indexed_events.keys - reconciled_events.map { |e| e[:id] }
  end
end

#output

# [
#   "evt_f80aaeb0",
#   "evt_85252717"
# ]