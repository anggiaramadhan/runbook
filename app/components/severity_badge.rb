# frozen_string_literal: true

class Components::SeverityBadge < Components::Base
  STYLES = {
    1 => "bg-sev-1 text-sev-1-fg",
    2 => "bg-sev-2 text-sev-2-fg",
    3 => "bg-sev-3 text-sev-3-fg"
  }.freeze

  def initialize(severity, size: :sm, with_word: false)
    @severity = Severity.from(severity)
    @size = size
    @with_word = with_word
  end

  def view_template
    if @with_word
      span(class: "inline-flex items-center gap-2") do
        span(class: badge_class) { @severity.label }
        span(class: "text-[11px] uppercase tracking-[0.18em] text-ink-3") { @severity.word }
      end
    else
      span(class: badge_class) { @severity.label }
    end
  end

  private

  def badge_class
    base = "inline-flex items-center justify-center font-mono font-semibold rounded-[3px] " \
           "#{STYLES[@severity.level]}"
    sizes = case @size
    when :xs then "h-5 w-7 text-[10.5px]"
    when :sm then "h-6 w-8 text-[12px]"
    when :md then "h-7 w-10 text-[13px]"
    when :lg then "h-8 w-12 text-[14px] tracking-[0.05em]"
    end
    "#{base} #{sizes}"
  end
end
