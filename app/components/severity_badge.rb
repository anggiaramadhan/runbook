# frozen_string_literal: true

class Components::SeverityBadge < Components::Base
  STYLES = {
    1 => "bg-sev-1 text-sev-1-fg",
    2 => "bg-sev-2 text-sev-2-fg",
    3 => "bg-sev-3 text-sev-3-fg"
  }.freeze

  LABELS = {1 => "S1", 2 => "S2", 3 => "S3"}.freeze
  WORDS = {1 => "Critical", 2 => "High", 3 => "Routine"}.freeze

  def initialize(severity, size: :sm, with_word: false)
    @severity = severity_to_int(severity)
    @size = size
    @with_word = with_word
  end

  def view_template
    if @with_word
      span(class: "inline-flex items-center gap-2") do
        span(class: badge_class) { LABELS[@severity] }
        span(class: "text-[11px] uppercase tracking-[0.18em] text-ink-3") { WORDS[@severity] }
      end
    else
      span(class: badge_class) { LABELS[@severity] }
    end
  end

  private

  def badge_class
    base = "inline-flex items-center justify-center font-mono font-semibold rounded-[3px] " \
           "#{STYLES[@severity]}"
    sizes = case @size
    when :xs then "h-5 w-7 text-[10.5px]"
    when :sm then "h-6 w-8 text-[12px]"
    when :md then "h-7 w-10 text-[13px]"
    when :lg then "h-8 w-12 text-[14px] tracking-[0.05em]"
    end
    "#{base} #{sizes}"
  end

  def severity_to_int(value)
    case value
    when Integer then value
    when "critical", :critical, "1", "S1" then 1
    when "high", :high, "2", "S2" then 2
    when "routine", :routine, "3", "S3" then 3
    else 3
    end
  end
end
