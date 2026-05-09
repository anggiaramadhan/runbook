# frozen_string_literal: true

class Components::PreviewPane < Components::Base
  def initialize(runbook:, draft:)
    @runbook = runbook
    @draft = draft
  end

  def view_template
    div(id: "live_preview", class: "px-6 py-5 overflow-auto prose-runbook") do
      div(class: "flex items-center gap-1.5 flex-wrap") do
        @runbook.tags.first(3).each { |t| render Components::TagPill.new(t.name) }
        sev = Runbook.severities[@runbook.severity]
        span(class: "inline-flex items-center gap-1.5 rounded-full bg-[#7A1F1F] text-[#FBF1E8] px-2.5 h-5 font-mono text-[10.5px] tracking-wider") do
          plain "SEV #{sev}"
        end
      end
      h1(class: "font-display text-[36px] leading-[1.05] tracking-tight mt-3") { @runbook.title }
      p(class: "mt-2 text-[14px] text-ink-2 leading-relaxed") { @runbook.summary }
      div(class: "mt-5") do
        raw safe(MarkdownRenderer.render(@draft.body_markdown.to_s))
      end
    end
  end
end
