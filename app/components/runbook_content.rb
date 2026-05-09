# frozen_string_literal: true

class Components::RunbookContent < Components::Base
  def initialize(version)
    @version = version
    @sections = MarkdownRenderer.parse_sections(version.body_markdown.to_s)
  end

  def view_template
    article(class: "prose-runbook") do
      render_intro
      render_prerequisites if @sections[:prerequisites]
      render_environment_escalation
      render_procedure if @sections[:procedure]
      @sections[:other].each { |s| render_other(s) }
    end
  end

  private

  def render_intro
    return unless @sections[:intro].present?
    div { raw safe(MarkdownRenderer.render(@sections[:intro])) }
  end

  def render_prerequisites
    items = parse_check_items(@sections[:prerequisites])
    ready = items.count { |i| i[:checked] }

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
        items.each do |item|
          li(class: "flex items-start gap-3") do
            checkbox = item[:checked] ?
              %(<span class="mt-0.5 h-[18px] w-[18px] rounded-[5px] bg-[#3F4A2E] grid place-items-center text-[#FBF1E8] shrink-0"><svg viewBox="0 0 14 14" width="12" height="12" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="m3 7 3 3 5-6"/></svg></span>) :
              %(<span class="mt-0.5 h-[18px] w-[18px] rounded-[5px] bg-[#FBF8EF] ring-1 ring-rule-2 shrink-0"></span>)
            raw safe(checkbox)
            div(class: "flex-1") do
              span(class: item[:checked] ? "text-ink-2" : "text-ink") { item[:text] }
              if item[:hint]
                div(class: "mt-1 text-[12.5px] text-[#A85B1F]") do
                  span(class: "uppercase tracking-wide font-medium") { "Action required · " }
                  span { item[:hint] }
                end
              end
            end
          end
        end
      end
    end
  end

  def render_environment_escalation
    return unless @sections[:environment] || @sections[:escalation]
    div(class: "grid grid-cols-2 gap-3 my-6") do
      render_env_box if @sections[:environment]
      render_escalation_box if @sections[:escalation]
    end
  end

  def render_env_box
    rows = parse_kv_list(@sections[:environment])
    div(class: "rounded-xl border border-rule-2 bg-card px-5 py-4") do
      div(class: "flex items-center gap-2") do
        render Components::Icon.new(:desktop, klass: "text-ink-2")
        h3(class: "font-display text-[16px] tracking-tight !m-0") { "Environment" }
      end
      dl(class: "mt-3 grid grid-cols-[88px_1fr] gap-y-1.5 gap-x-2 text-[13px]") do
        rows.each do |k, v|
          dt(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium pt-0.5") { k.upcase }
          dd(class: "font-mono text-[12.5px] text-ink") { v }
        end
      end
    end
  end

  def render_escalation_box
    items = @sections[:escalation].to_s.lines.map(&:strip).reject(&:empty?)
    div(class: "rounded-xl border border-rule-2 bg-card px-5 py-4") do
      div(class: "flex items-center gap-2") do
        render Components::Icon.new(:warning, klass: "text-[#A85B1F]")
        h3(class: "font-display text-[16px] tracking-tight !m-0") { "Escalation" }
      end
      ol(class: "mt-3 space-y-2.5 text-[13px] !p-0") do
        items.each_with_index do |line, idx|
          line = line.sub(/^[-*]\s*/, "")
          name, detail = line.split("—", 2).map { it&.strip }
          li(class: "flex items-start gap-3") do
            span(class: "mt-0.5 h-5 w-5 grid place-items-center rounded-full bg-paper-2 text-ink-2 font-mono text-[11px]") { (idx + 1).to_s }
            div do
              div(class: "font-medium") { name }
              div(class: "text-[12.5px] text-ink-3") { detail } if detail
            end
          end
        end
      end
    end
  end

  def render_procedure
    body = @sections[:procedure].to_s
    intro, *_ = body.split(/^###\s+/, 2)

    div(class: "mt-10") do
      div(class: "flex items-baseline gap-3") do
        span(class: "font-mono text-[12px] text-ink-3 tracking-wider") { "§ 01" }
        h2(class: "font-display text-[28px] tracking-tight !m-0") { "Procedure" }
      end
      if intro.present?
        div(class: "mt-3 text-[15px] text-ink-2") { raw safe(MarkdownRenderer.render(intro)) }
      end
      remainder = body.sub(/\A.*?(?=^###\s+|\z)/m, "")
      div(class: "mt-2") do
        steps_md = remainder
        steps_md.scan(/^###\s+(\d+)[.\s]+([^\n]+)\n(.*?)(?=^###\s+|\z)/m).each do |num, title, content|
          render_procedure_step(num, title, content)
        end
      end
    end
  end

  def render_procedure_step(num, title, content)
    div(class: "mt-7") do
      div(class: "flex items-center gap-3") do
        span(class: "runbook-section-num") { num }
        h3(class: "!m-0 text-[15.5px] font-semibold") { title.strip }
      end
      div(class: "mt-2 ml-[34px]") do
        raw safe(MarkdownRenderer.render(content))
      end
    end
  end

  def render_other(section)
    return unless section[:body].present?
    div(class: "mt-8") do
      h2(class: "font-display text-[24px] tracking-tight") { section[:title] }
      div { raw safe(MarkdownRenderer.render(section[:body])) }
    end
  end

  def parse_check_items(markdown)
    items = []
    markdown.to_s.lines.each do |line|
      line = line.strip
      next if line.empty?
      if (m = line.match(/^[-*]\s*\[([ xX])\]\s*(.+)$/))
        text = m[2]
        hint = nil
        if text.include?("—")
          parts = text.split("—", 2)
          text = parts[0].strip
          hint = parts[1].strip
        end
        items << {checked: m[1].downcase == "x", text: text, hint: hint, explicit: true}
      elsif (m = line.match(/^[-*]\s*(.+)$/))
        items << {checked: true, text: m[1].strip, hint: nil, explicit: false}
      end
    end
    items
  end

  def parse_kv_list(markdown)
    rows = []
    markdown.to_s.lines.each do |line|
      line = line.strip.sub(/^[-*]\s*/, "")
      if (m = line.match(/^\*\*([^*]+):\*\*\s*(.+)$/))
        rows << [m[1].strip, m[2].strip]
      elsif (m = line.match(/^\*\*([^*]+)\*\*\s*[:-]?\s*(.+)$/))
        rows << [m[1].strip.delete_suffix(":"), m[2].strip]
      end
    end
    rows
  end
end
