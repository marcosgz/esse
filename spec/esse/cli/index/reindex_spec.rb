# frozen_string_literal: true

require 'spec_helper'
require 'support/cli_helpers'
require 'esse/cli/index/reindex'

RSpec.describe Esse::CLI::Index::Reindex, type: :cli do
  describe '#reindex' do
    before do
      stub_index(:counties)
      stub_index(:cities)
    end

    it 'requires an index class' do
      expect {
        cli_exec(%w[index reindex --from=old --to=new])
      }.to raise_error(Esse::CLI::InvalidOption, /at least one index class/)
    end

    it 'waits for each requested index by default' do
      allow(CountiesIndex).to receive(:reindex).and_return('completed' => true)
      allow(CitiesIndex).to receive(:reindex).and_return('completed' => true)
      cli_exec(%w[index reindex CountiesIndex CitiesIndex --from=old --to=new])

      expect([CountiesIndex, CitiesIndex]).to all(have_received(:reindex).with(
        hash_including(wait_for_completion: true, poll_interval: 30)
      ))
    end

    it 'returns the task id without polling when requested', :aggregate_failures do
      allow(CountiesIndex).to receive(:reindex).and_return('task' => 'node:123')
      expect {
        Esse::CLI.start(%w[index reindex CountiesIndex --from=old --to=new --no-wait-for-completion --wait-interval=3])
      }.to output(/task node:123/).to_stdout
      expect(CountiesIndex).to have_received(:reindex).with(hash_including(wait_for_completion: false, poll_interval: 3))
    end

    it 'submits the reindex request and polls the returned task id', :aggregate_failures do
      api = instance_double(Esse::Transport)
      allow(CountiesIndex.cluster).to receive(:api).and_return(api)
      allow(api).to receive(:reindex).and_return('task' => 'node:123')
      allow(api).to receive(:task).and_return('completed' => true, 'response' => {})
      cli_exec(%w[index reindex CountiesIndex --from=old --to=new])

      expect(api).to have_received(:reindex).with(
        body: {
          source: { index: CountiesIndex.index_name(suffix: 'old') },
          dest: { index: CountiesIndex.index_name(suffix: 'new') }
        },
        scroll: '30m',
        wait_for_completion: false
      )
      expect(api).to have_received(:task).with(id: 'node:123')
    end

    [%w[--from=old --to=old], ['--from= ', '--to=new'], %w[--from=old --to=new --wait-interval=0]].each do |options|
      it "rejects #{options.inspect} before sending a request", :aggregate_failures do
        allow(CountiesIndex).to receive(:reindex)
        expect {
          cli_exec(%w[index reindex CountiesIndex] + options)
        }.to raise_error(Esse::CLI::InvalidOption)
        expect(CountiesIndex).not_to have_received(:reindex)
      end
    end

    it 'reports failed tasks and partial failures' do
      allow(CountiesIndex).to receive(:reindex).and_return(
        { 'error' => { 'type' => 'index_not_found_exception' } },
        { 'response' => { 'failures' => [{ 'status' => 409 }] } },
        { 'response' => { 'timed_out' => true } }
      )
      3.times do
        expect {
          cli_exec(%w[index reindex CountiesIndex --from=old --to=new])
        }.to raise_error(Esse::CLI::Error, /Reindexing .* failed/)
      end
    end
  end
end
