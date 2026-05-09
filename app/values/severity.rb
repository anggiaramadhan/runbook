class Severity
  LEVELS = [
    {key: :critical, level: 1, label: "S1", word: "Critical", color: "#7A1F1F"},
    {key: :high, level: 2, label: "S2", word: "High", color: "#A85B1F"},
    {key: :routine, level: 3, label: "S3", word: "Routine", color: "#3F4A2E"}
  ].freeze

  BY_KEY = LEVELS.index_by { it[:key] }.freeze
  BY_LEVEL = LEVELS.index_by { it[:level] }.freeze
  BY_LABEL = LEVELS.index_by { it[:label] }.freeze

  attr_reader :key, :level, :label, :word, :color

  def initialize(spec)
    @key = spec.fetch(:key)
    @level = spec.fetch(:level)
    @label = spec.fetch(:label)
    @word = spec.fetch(:word)
    @color = spec.fetch(:color)
  end

  def self.all
    @all ||= LEVELS.map { |spec| new(spec) }
  end

  def self.from(value)
    return value if value.is_a?(Severity)

    spec = case value
    when Integer then BY_LEVEL[value]
    when Symbol then BY_KEY[value]
    when /\AS([123])\z/ then BY_LEVEL[$1.to_i]
    when /\A\d+\z/ then BY_LEVEL[value.to_i]
    when String then BY_KEY[value.to_sym]
    end

    raise ArgumentError, "Unknown severity: #{value.inspect}" unless spec

    all.find { it.key == spec[:key] }
  end

  def ==(other)
    other.is_a?(Severity) && key == other.key
  end
  alias_method :eql?, :==

  def hash = key.hash
end
