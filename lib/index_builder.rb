# frozen_string_literal: true

class IndexBuilder
  # @param collection [Array<Hash>] The array of data to index
  # @param key [Symbol] The hash key to index by (e.g. :id or :reference_id)
  # @return [Hash] A hash with :indexed (Hash) and :duplicates (Array)
  def self.call(collection:, key:)
    # Single O(n) pass: group all items by the given key, dropping items with nil keys.
    # Subsequent operations run on unique keys only (u <= n), keeping total complexity O(n).
    grouped = collection.group_by { |item| item[key] }.reject { |k, _| k.nil? }

    {
      # First-seen wins: keep only the first item per key
      indexed: grouped.transform_values(&:first),
      # Any key with more than one item in its group is a duplicate
      duplicates: grouped.select { |_, v| v.size > 1 }.keys
    }
  end
end

#output:
# eventos:
# {
#   # 1. El diccionario O(1) para búsquedas instantáneas
#   indexed: {
#     "evt_1d7065ee" => {
#       id: "evt_1d7065ee",
#       type: "deposit",
#       user_id: "user_0003",
#       amount: 4936,
#       timestamp: "2024-01-01T00:00:00"
#     },
#     "evt_0b55cbdc" => {
#       id: "evt_0b55cbdc",
#       type: "withdrawal",
#       user_id: "user_0010",
#       amount: 1000,
#       timestamp: "2024-01-02T10:00:00"
#     },
#     # ... (resto de eventos únicos) ...
    
#     # Este es el evento que venía duplicado en el JSON original. 
#     # El IndexBuilder se ha quedado SOLO con la primera aparición (amount: 9908).
#     "evt_f80aaeb0" => {
#       id: "evt_f80aaeb0",
#       type: "deposit",
#       user_id: "user_0042",
#       amount: 9908, 
#       timestamp: "2024-01-03T15:30:00"
#     }
#   },

#   # 2. El registro de anomalías (IDs que aparecían más de una vez en el JSON)
#   duplicates: [
#     "evt_f80aaeb0"
#   ]
# }


# {
#   indexed: {
#     # Fíjate que la clave del hash AHORA es el reference_id (el ID del evento)
#     "evt_1d7065ee" => {
#       id: "txn_7928c0e2",
#       type: "deposit",
#       reference_id: "evt_1d7065ee",
#       amount: 4936,
#       timestamp: "2024-01-01T00:02:00"
#     },
#     "evt_0b55cbdc" => {
#       id: "txn_0ac1bde9",
#       type: "deposit",
#       reference_id: "evt_0b55cbdc",
#       amount: 9718,
#       timestamp: "2024-01-01T00:03:00"
#     },
#     "evt_c26717ed" => {
#       id: "txn_efb59262",
#       type: "withdrawal",
#       reference_id: "evt_c26717ed",
#       amount: 5150,
#       timestamp: "2024-01-01T00:10:00"
#     },
#     # ¡OJO A ESTE EDGE CASE!
#     "evt_bogus_0d6fc3" => {
#       id: "txn_87741495",
#       type: "withdrawal",
#       reference_id: "evt_bogus_0d6fc3", # "bogus" significa falso/inventado
#       amount: 1028,
#       timestamp: "2024-01-01T00:17:00"
#     }
#   },
  
#   # En este JSON de transacciones no hay duplicates, así que devuelve un array vacío
#   duplicates: [] 
# }