module Runbooks
  class DraftInput
    PERMITTED = [:title, :summary, :severity, :body_markdown].freeze

    attr_reader :title, :summary, :severity, :body_markdown, :present_keys

    def self.from_params(params)
      attrs = params.respond_to?(:require) ?
        params.require(:runbook).permit(*PERMITTED).to_h.symbolize_keys :
        params.to_h.symbolize_keys
      new(attrs)
    end

    def self.empty
      new({})
    end

    def initialize(attrs)
      attrs = attrs.to_h.symbolize_keys
      @title = attrs[:title]
      @summary = attrs[:summary]
      @severity = attrs[:severity]
      @body_markdown = attrs[:body_markdown]
      @present_keys = attrs.keys.select { |k| PERMITTED.include?(k) }.to_set
    end

    def severity_level
      return nil if severity.nil? || severity == ""
      Severity.from(severity).level
    end

    def includes?(key)
      present_keys.include?(key)
    end

    def empty?
      present_keys.empty?
    end
  end
end
