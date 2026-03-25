# frozen_string_literal: true

# CLI entry point for the reconciliation tool.
# Usage: ruby run.rb <events_file.json> <bank_txns_file.json>
# Example: ruby run.rb events_with_withdrawals.json bank_txns_with_withdrawals.json

require 'json'
require_relative 'reconciler'

events_file   = ARGV[0]
bank_txns_file = ARGV[1]

if events_file.nil? || bank_txns_file.nil?
  warn 'Usage: ruby run.rb <events_file.json> <bank_txns_file.json>'
  exit 1
end

# JSON parsing belongs here, not in the Reconciler or Indexer.
# Note: reconciler_spec.rb also parses JSON fixtures directly — this is intentional.
# It is an integration spec for the Reconciler (domain), not a system spec for run.rb
# (infrastructure). Testing File.read, ARGV, and puts would add fragility without value.
# This file is the infrastructure adapter: it reads from the outside world (files, ARGV)
# and hands plain Ruby collections to the domain. The Reconciler knows nothing about
# files or JSON — so it stays decoupled from the data source. Tomorrow the input could
# come from an API, a database, or a Kafka stream; the Reconciler would not change.
events    = JSON.parse(File.read(events_file),    symbolize_names: true)
bank_txns = JSON.parse(File.read(bank_txns_file), symbolize_names: true)

report = Reconciler.build.run_report(events: events, bank_txns: bank_txns)

puts JSON.pretty_generate(report)
