# frozen_string_literal: true

require 'json'
require_relative '../lib/index_builder'

RSpec.describe IndexBuilder do
  let(:events) do
    JSON.parse(File.read(File.join(__dir__, 'fixtures/events.json')), symbolize_names: true)
  end

  let(:bank_txns) do
    JSON.parse(File.read(File.join(__dir__, 'fixtures/bank_txns.json')), symbolize_names: true)
  end

  describe '.call' do
    context 'when indexing events by :id' do
      subject(:index_builder) { described_class.call(collection: events, key: :id) }

      it 'indexes all unique events' do
        expect(index_builder[:indexed].keys).to contain_exactly(
          'evt_1d7065ee', 'evt_0b55cbdc', 'evt_c26717ed', 'evt_f80aaeb0', 'evt_85252717'
        )
      end

      it 'stores the full event object as the value' do
        expect(index_builder[:indexed]['evt_1d7065ee']).to eq(
          id: 'evt_1d7065ee',
          type: 'deposit',
          user_id: 'user_0003',
          amount: 4936,
          timestamp: '2024-01-01T00:00:00'
        )
      end

      it 'keeps the first occurrence of a duplicate (first-seen wins)' do
        expect(index_builder[:indexed]['evt_f80aaeb0'][:amount]).to eq(9908)
      end

      it 'collects duplicate event ids' do
        expect(index_builder[:duplicates]).to eq(['evt_f80aaeb0'])
      end
    end

    context 'when indexing bank transactions by :reference_id' do
      subject(:index_builder) { described_class.call(collection: bank_txns, key: :reference_id) }

      it 'uses each reference_id as the index key' do
        expect(index_builder[:indexed].keys).to contain_exactly(
          'evt_1d7065ee', 'evt_0b55cbdc', 'evt_c26717ed', 'evt_bogus_0d6fc3'
        )
      end

      it 'returns no duplicates' do
        expect(index_builder[:duplicates]).to be_empty
      end
    end

    context 'when the collection is empty' do
      subject(:index_builder) { described_class.call(collection: [], key: :id) }

      it 'returns an empty indexed hash' do
        expect(index_builder[:indexed]).to be_empty
      end

      it 'returns an empty duplicates array' do
        expect(index_builder[:duplicates]).to be_empty
      end
    end
  end
end
