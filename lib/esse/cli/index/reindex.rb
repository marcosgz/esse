# frozen_string_literal: true

require_relative 'base_operation'

module Esse
  module CLI
    class Index::Reindex < Index::BaseOperation
      def run
        validate_indices_option!
        if @options[:from].strip.empty? || @options[:to].strip.empty?
          raise InvalidOption, 'Both --from and --to must be non-empty index suffixes.'
        end
        unless @options[:wait_interval].is_a?(Integer) && @options[:wait_interval].positive?
          raise InvalidOption, '--wait-interval must be a positive integer.'
        end

        indices.each do |index|
          source = index.index_name(suffix: @options[:from])
          dest = index.index_name(suffix: @options[:to])
          raise InvalidOption, 'Source and destination indices must be different.' if source == dest

          result = index.reindex(
            body: { source: { index: source }, dest: { index: dest } },
            wait_for_completion: @options[:wait_for_completion],
            poll_interval: @options[:wait_interval]
          )
          response = result['response'] || {}
          if result['error'] || response['timed_out'] || response['failures']&.any?
            raise Error, "Reindexing #{source} to #{dest} failed."
          end
          next if @options[:wait_for_completion] || @options[:silent]

          print_message('Reindexing %<source>s to %<dest>s: task %<task>s', source: source, dest: dest, task: result['task'])
        end
      end
    end
  end
end
