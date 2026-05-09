# frozen_string_literal: true

class Components::RunbookContent < Components::Base
  def initialize(presenter)
    @presenter = presenter
  end

  def view_template
    article(class: "prose-runbook") do
      render_intro
      render_prerequisites if @presenter.has_prerequisites?
      render_environment_escalation
      render_procedure if @presenter.has_procedure?
      @presenter.other_sections.each { |s| render_other(s) }
    end
  end

  private

  def render_intro
    return unless (html = @presenter.intro_html)
    div { raw safe(html) }
  end

  def render_prerequisites
    items = @presenter.prerequisites_items
    ready = items.count(&:checked)

    div(class: "rounded-xl border border-[#A85B1F]/40 bg-[#F8E8C9]/40 px-5 py-4 my-6") do
      div(class: "flex items-center justify-between") do
        div(class: "flex items-center gap-2.5") do
          render Components::Icon.new(:warning, klass: "text-[#A85B1F]")
          h3(class: "font-display text-[18px] tracking-tight !m-0") { "Prerequisites" }
          span(class: "ml-2 inline-flex items-center h-5 px-2 rounded-full bg-[#A85B1F] text-[#FBF1E8] font-mono text-[10.5px] tracking-wider") { "CHECK BEFORE RUN" }
        end
        span(class: "text-[12.5px] text-ink-3 tabular-nums") { "#{ready} of #{items.size} ready" }
      end
      ul(class: "mt-4 space-y-2.5") do
        items.each { |item| render_prereq_item(item) }
      end
    end
  end

  def render_prereq_item(item)
    li(class: "flex items-start gap-3") do
      checkbox = item.checked ?
        %(<span class="mt-0.5 h-[18px] w-[18px] rounded-[5px] bg-[#3F4A2E] grid place-items-center text-[#FBF1E8] shrink-0"><svg viewBox="0 0 14 14" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="m3 7 3 3 5-6"/></svg></span>) :
        %(<span class="mt-0.5 h-[18px] w-[18px] rounded-[5px] bg-[#FBF8EF] ring-1 ring-rule-2 shrink-0"></span>)
      raw safe(checkbox)
      div(class: "flex-1") do
        span(class: item.checked ? "text-ink-2" : "text-ink") { item.text }
        if item.hint
          div(class: "mt-1 text-[12.5px] text-[#A85B1F]") do
            span(class: "uppercase tracking-wide font-medium") { "Action required · " }
            span { item.hint }
          end
        end
      end
    end
  end

  def render_environment_escalation
    return unless @presenter.has_environment? || @presenter.has_escalation?
    div(class: "grid grid-cols-2 gap-3 my-6") do
      render_env_box if @presenter.has_environment?
      render_escalation_box if @presenter.has_escalation?
    end
  end

  def render_env_box
    div(class: "rounded-xl border border-rule-2 bg-card px-5 py-4") do
      div(class: "flex items-center gap-2") do
        render Components::Icon.new(:desktop, klass: "text-ink-2")
        h3(class: "font-display text-[16px] tracking-tight !m-0") { "Environment" }
      end
      dl(class: "mt-3 grid grid-cols-[88px_1fr] gap-y-1.5 gap-x-2 text-[13px]") do
        @presenter.environment_rows.each do |row|
          dt(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium pt-0.5") { row.key.upcase }
          dd(class: "font-mono text-[12.5px] text-ink") { row.value }
        end
      end
    end
  end

  def render_escalation_box
    div(class: "rounded-xl border border-rule-2 bg-card px-5 py-4") do
      div(class: "flex items-center gap-2") do
        render Components::Icon.new(:warning, klass: "text-[#A85B1F]")
        h3(class: "font-display text-[16px] tracking-tight !m-0") { "Escalation" }
      end
      ol(class: "mt-3 space-y-2.5 text-[13px] !p-0") do
        @presenter.escalation_steps.each do |step|
          li(class: "flex items-start gap-3") do
            span(class: "mt-0.5 h-5 w-5 grid place-items-center rounded-full bg-paper-2 text-ink-2 font-mono text-[11px]") { step.position.to_s }
            div do
              div(class: "font-medium") { step.name }
              div(class: "text-[12.5px] text-ink-3") { step.detail } if step.detail
            end
          end
        end
      end
    end
  end

  def render_procedure
    div(class: "mt-10") do
      div(class: "flex items-baseline gap-3") do
        span(class: "font-mono text-[12px] text-ink-3 tracking-wider") { "§ 01" }
        h2(class: "font-display text-[28px] tracking-tight !m-0") { "Procedure" }
      end
      if (intro_html = @presenter.procedure_intro_html)
        div(class: "mt-3 text-[15px] text-ink-2") { raw safe(intro_html) }
      end
      div(class: "mt-2") do
        @presenter.procedure_steps.each { |step| render_procedure_step(step) }
      end
    end
  end

  def render_procedure_step(step)
    div(class: "mt-7") do
      div(class: "flex items-center gap-3") do
        span(class: "runbook-section-num") { step.number }
        h3(class: "!m-0 text-[15.5px] font-semibold") { step.title }
      end
      div(class: "mt-2 ml-[34px]") do
        raw safe(step.html)
      end
    end
  end

  def render_other(section)
    return if section.html.blank?
    div(class: "mt-8") do
      h2(class: "font-display text-[24px] tracking-tight") { section.title }
      div { raw safe(section.html) }
    end
  end
end
