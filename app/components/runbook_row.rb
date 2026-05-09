# frozen_string_literal: true

class Components::RunbookRow < Components::Base
  def initialize(runbook, current_user: nil)
    @runbook = runbook
    @current_user = current_user
  end

  def view_template
    a(
      href: helpers.runbook_path(@runbook),
      class: "grid items-center gap-4 px-5 py-4 border-t border-rule-2/40 hover:bg-paper-2/40 transition-colors",
      style: "grid-template-columns: 36px 1fr 240px 130px 130px 32px;"
    ) do
      div(class: "flex items-center justify-center") do
        render Components::SeverityBadge.new(@runbook.severity_label)
      end

      div(class: "min-w-0") do
        div(class: "flex items-center gap-2") do
          h3(class: "font-display text-[16px] tracking-tight truncate") { @runbook.title }
          render Components::Icon.new(:star, size: 13, klass: "text-ink-3 hover:text-ink shrink-0")
        end
        p(class: "mt-0.5 text-[13px] text-ink-2 line-clamp-1") { @runbook.summary }
      end

      div(class: "flex items-center gap-1.5 flex-wrap") do
        @runbook.tags.first(2).each do |t|
          render Components::TagPill.new(t.name)
        end
        if @runbook.tags.size > 2
          span(class: "text-[12px] text-ink-3 tabular-nums") { "+#{@runbook.tags.size - 2}" }
        end
      end

      div do
        render Components::AvatarStack.new(owners, max: 2, extra: extra_owner_count, size: 26)
      end

      div(class: "text-[13px]") do
        div(class: "text-ink-2") { updated_in_words }
        div(class: "text-[11px] text-ink-3 mt-0.5 font-mono") { "v#{version_number} · #{@runbook.runs_count} runs" }
      end

      div(class: "text-ink-3 hover:text-ink justify-self-end") do
        render Components::Icon.new(:dots, size: 18)
      end
    end
  end

  private

  def owners
    [@runbook.current_version&.authored_by, @runbook.owner_team&.users&.first].compact.uniq
  end

  def extra_owner_count
    [@runbook.owner_team&.users&.size.to_i - 1, 0].max
  end

  def updated_in_words
    delta = Time.current - @runbook.updated_at
    case delta
    when 0..3600 then "#{(delta / 60).round}m ago"
    when 0..(86400) then "#{(delta / 3600).round}h ago"
    when 0..(86400 * 2) then "Yesterday"
    when 0..(86400 * 7) then "#{(delta / 86400).round}d ago"
    when 0..(86400 * 14) then "Last week"
    else "#{(delta / 86400 / 7).round}w ago"
    end
  end

  def version_number
    @runbook.current_version&.number || 1
  end
end
