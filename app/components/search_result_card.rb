# frozen_string_literal: true

class Components::SearchResultCard < Components::Base
  def initialize(presenter)
    @presenter = presenter
    @runbook = presenter.runbook
  end

  def view_template
    a(href: helpers.runbook_path(@runbook), class: "block rounded-2xl bg-card border border-rule-2/60 px-6 py-5 hover:border-rule-2 hover:shadow-sm transition") do
      div(class: "flex items-start justify-between gap-4") do
        div(class: "flex items-center gap-3") do
          render Components::SeverityBadge.new(@runbook.severity_label)
          h3(class: "font-display text-[18px] tracking-tight") { @runbook.title }
          if (label = @presenter.match_label)
            span(class: "text-[11.5px] text-[#A85B1F] tabular-nums font-medium") { label }
          end
        end
        div(class: "text-[11.5px] text-ink-3 font-mono shrink-0") do
          plain "#{updated_in_words} · v#{@runbook.current_version&.number || 1}"
        end
      end
      p(class: "mt-3 text-[13.5px] text-ink-2 leading-relaxed") { @runbook.summary }
      if @presenter.has_snippet?
        div(class: "mt-3 rounded-md bg-paper-2/40 px-4 py-3 text-[12.5px] font-mono leading-relaxed") do
          div(class: "text-[10.5px] text-ink-3 mb-1.5") { "match in §" }
          raw safe(@presenter.snippet_html)
        end
      end
      div(class: "mt-4 flex items-center justify-between") do
        div(class: "flex items-center gap-1.5 flex-wrap") do
          @runbook.tags.first(3).each { |t| render Components::TagPill.new(t.name) }
        end
        div(class: "flex items-center gap-2 text-[12px] text-ink-3") do
          render Components::Avatar.new(@runbook.current_version&.authored_by, size: 22) if @runbook.current_version&.authored_by
          span { @runbook.owner_team&.name }
          span(class: "tabular-nums") { "#{@runbook.runs_count} runs" }
        end
      end
    end
  end

  private

  def updated_in_words
    RelativeTime.format(@runbook.updated_at)
  end
end
