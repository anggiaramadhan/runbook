# frozen_string_literal: true

class Components::TagPill < Components::Base
  DOT_COLORS = {
    "database" => "#3F4A2E",
    "postgres" => "#5B6B47",
    "replication" => "#A85B1F",
    "billing" => "#B0563A",
    "stripe" => "#7A8068",
    "redis" => "#7A1F1F",
    "cache" => "#9C8344",
    "events" => "#7A8068",
    "cdn" => "#5C6E63",
    "ops" => "#6F6B5E",
    "pagerduty" => "#7A1F1F",
    "wal" => "#9A6E2E",
    "monitoring" => "#3F4A2E",
    "grafana" => "#A85B1F",
    "queue" => "#7A8068",
    "on-call" => "#B0563A",
    "webhooks" => "#7A8068",
    "auth" => "#7A1F1F",
    "ingest" => "#5B6B47",
    "payments" => "#B0563A",
    "deploy" => "#3F4A2E",
    "migrations" => "#A85B1F",
    "backup" => "#5C6E63",
    "performance" => "#9A6E2E"
  }.freeze

  def initialize(name, count: nil, size: :sm, dot: true, href: nil, removable: false, active: false)
    @name = name.to_s
    @count = count
    @size = size
    @dot = dot
    @href = href
    @removable = removable
    @active = active
  end

  def view_template
    klass = +"inline-flex items-center gap-1.5 rounded-full px-2.5 py-0.5 text-[12px] font-medium ring-1 transition-colors"
    klass << if @active
      " bg-ink text-paper ring-ink"
    else
      " bg-paper-2/70 text-ink-2 ring-rule-2/60 hover:bg-paper-2"
    end
    klass << " text-[13px] py-1 px-3" if @size == :lg

    if @href
      a(href: @href, class: klass) { content }
    else
      span(class: klass) { content }
    end
  end

  private

  def content
    if @dot
      span(
        class: "h-2 w-2 rounded-[2px] inline-block",
        style: "background: #{DOT_COLORS[@name] || "#A85B1F"}"
      )
    end
    span { @name }
    if @count
      span(class: "tabular-nums ml-1 #{@active ? "text-paper-2/70" : "text-ink-3"}") { @count.to_s }
    end
    if @removable
      raw safe(%(<svg viewBox="0 0 12 12" width="12" height="12" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" class="ml-0.5 -mr-1 opacity-60"><path d="m3 3 6 6M9 3l-6 6"/></svg>))
    end
  end
end
