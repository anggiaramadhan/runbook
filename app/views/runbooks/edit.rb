# frozen_string_literal: true

class Views::Runbooks::Edit < Views::Base
  def initialize(runbook:, draft:, current_user:, popular_tags:)
    @runbook = runbook
    @draft = draft
    @current_user = current_user
    @popular_tags = popular_tags
  end

  def view_template
    render Components::Shell.new(
      active: :drafts,
      current_user: @current_user,
      popular_tags: @popular_tags
    ) do
      div(class: "px-12 pt-5 pb-20 max-w-[1440px] mx-auto") do
        render_topbar
        div(class: "mt-5 grid grid-cols-[64px_1fr_1fr] gap-4 min-h-[calc(100vh-180px)]") do
          render_insert_palette
          render_editor_pane
          render_preview_pane
        end
      end
    end
  end

  private

  def render_topbar
    div(class: "flex items-center justify-between text-[13px]") do
      div(class: "flex items-center gap-2 text-ink-3") do
        a(href: helpers.root_path, class: "inline-flex items-center gap-1 hover:text-ink") do
          render Components::Icon.new(:chevron_left, size: 14)
          plain "Runbooks"
        end
        span(class: "text-rule-2") { "/" }
        span(class: "hover:text-ink") { "Editing" }
        span(class: "text-rule-2") { "/" }
        span(class: "text-ink") { @runbook.title }
        span(class: "ml-2 inline-flex items-center gap-1 h-5 px-2 rounded-full bg-[#A85B1F] text-[#FBF1E8] font-mono text-[10.5px] tracking-wider") do
          span(class: "h-1 w-1 rounded-full bg-[#FBF1E8]")
          plain "DRAFT"
        end
        span(class: "ml-3 text-[12px] text-ink-3") do
          plain "Autosaved "
          span(id: "autosave-stamp", class: "tabular-nums") { autosave_label }
          plain " · v#{@draft.number}-draft"
        end
      end
      div(class: "flex items-center gap-3") do
        a(href: helpers.runbook_path(@runbook), class: "text-[12.5px] text-ink-3 hover:text-ink") { "Discard" }
        button(class: "inline-flex items-center gap-2 h-9 px-4 rounded-md bg-paper-2 ring-1 ring-rule-2 text-[12.5px] font-medium hover:bg-paper-2/80") do
          render Components::Icon.new(:bookmark, size: 13)
          plain "Save draft"
        end
        form(action: helpers.publish_runbook_path(@runbook), method: "post", class: "contents") do
          input(type: "hidden", name: "authenticity_token", value: helpers.form_authenticity_token)
          button(type: "submit", class: "inline-flex items-center gap-2 h-9 px-4 rounded-md bg-ink text-paper text-[12.5px] font-medium") do
            render Components::Icon.new(:lightning, size: 13)
            plain "Publish v#{@draft.number}"
          end
        end
      end
    end
  end

  def render_insert_palette
    aside(class: "rounded-xl bg-paper-2/40 ring-1 ring-rule-2/40 p-2 flex flex-col items-center gap-2 self-start") do
      div(class: "text-[10px] uppercase tracking-[0.18em] text-ink-3 font-medium pt-1") { "Insert" }
      [
        [:hash, "T", "H2"],
        [:hash, "P", nil],
        [:lightning, "code", nil],
        [:warning, "prereq", "active"],
        [:desktop, "env", nil],
        [:warning, "esc.", nil],
        [:check, "check", nil]
      ].each do |icon, label, state|
        klass = "h-12 w-12 rounded-lg grid place-items-center text-[10.5px] flex flex-col items-center justify-center gap-0.5 "
        klass += (state == "active") ? "bg-[#A85B1F]/15 text-[#A85B1F] ring-1 ring-[#A85B1F]/40" : "text-ink-3 hover:bg-paper-2/70"
        button(class: klass, type: "button") do
          render Components::Icon.new(icon, size: 16)
          span { label }
        end
      end
    end
  end

  def render_editor_pane
    section(class: "rounded-2xl bg-card border border-rule-2/60 overflow-hidden flex flex-col") do
      div(class: "px-5 py-4 border-b border-rule-2/40") do
        div(class: "flex items-center justify-between") do
          span(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { "Title" }
          span(class: "text-[11.5px] text-ink-3 font-mono") { "#{@runbook.title.length} / 80" }
        end
        form(
          action: helpers.runbook_draft_path(@runbook), method: "post",
          data: {controller: "editor", editor_target: "form", turbo_frame: "_top"},
          class: "contents"
        ) do
          input(type: "hidden", name: "_method", value: "patch")
          input(type: "hidden", name: "authenticity_token", value: helpers.form_authenticity_token)
          input(
            type: "text", name: "runbook[title]", value: @runbook.title,
            class: "block w-full mt-1 bg-transparent border-0 outline-none font-display text-[28px] tracking-tight",
            data: {editor_target: "input", action: "input->editor#scheduleSave"}
          )

          div(class: "mt-3 flex items-center gap-2 flex-wrap") do
            span(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium mr-1") { "Tags" }
            @runbook.tags.each { |t| render Components::TagPill.new(t.name, removable: true) }
            a(href: "#", class: "inline-flex items-center gap-1 h-6 px-2 rounded-full bg-paper-2/60 ring-1 ring-rule-2/60 text-[12px] text-ink-3 hover:text-ink") do
              render Components::Icon.new(:plus, size: 11)
              plain "Add tag"
            end
            div(class: "ml-auto flex items-center gap-2") do
              span(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { "Severity" }
              select(
                name: "runbook[severity]",
                class: "h-7 px-2 rounded-md bg-paper-2/60 ring-1 ring-rule-2/60 text-[12.5px]",
                data: {editor_target: "input", action: "change->editor#scheduleSave"}
              ) do
                Runbook::SEVERITIES.each do |key, val|
                  option(value: key.to_s, selected: @runbook.severity == key.to_s) { "#{val} #{key.to_s.capitalize}" }
                end
              end
            end
          end

          div(class: "flex-1 flex items-stretch") do
            div(class: "shrink-0 px-3 pt-2 text-right text-[12.5px] text-ink-3 font-mono leading-[1.65] select-none border-r border-rule-2/30 bg-paper-2/30") do
              line_count = (@draft.body_markdown.to_s.lines.count + 4)
              line_count.times { |i| div { (i + 1).to_s.rjust(2, "0") } }
            end
            textarea(
              name: "runbook[body_markdown]",
              class: "flex-1 px-4 py-3 bg-transparent border-0 outline-none resize-none font-mono text-[13px] leading-[1.65] min-h-[440px]",
              data: {editor_target: "input", action: "input->editor#scheduleSave"},
              spellcheck: "false"
            ) { @draft.body_markdown.to_s }
          end
        end
      end
    end
  end

  def render_preview_pane
    section(class: "rounded-2xl bg-card border border-rule-2/60 overflow-hidden flex flex-col") do
      div(class: "px-5 py-3 border-b border-rule-2/40 flex items-center justify-between") do
        span(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium inline-flex items-center gap-1.5") do
          render Components::Icon.new(:eye, size: 13)
          plain "Live Preview"
        end
        div(class: "inline-flex items-center h-7 rounded-full bg-paper-2/60 ring-1 ring-rule-2/50 p-0.5 text-[12px] text-ink-3") do
          %w[Read Run Diff].each do |label|
            span(class: "h-6 px-3 inline-flex items-center rounded-full #{"bg-paper text-ink shadow-sm" if label == "Read"}") { (label == "Diff") ? "Diff vs v#{[@draft.number - 1, 1].max}" : label }
          end
        end
      end
      div(id: "live_preview", class: "px-6 py-5 overflow-auto prose-runbook") do
        render_preview
      end
    end
  end

  def render_preview
    div(class: "flex items-center gap-1.5 flex-wrap") do
      @runbook.tags.first(3).each { |t| render Components::TagPill.new(t.name) }
      span(class: "inline-flex items-center gap-1.5 rounded-full bg-[#7A1F1F] text-[#FBF1E8] px-2.5 h-5 font-mono text-[10.5px] tracking-wider") do
        plain "SEV #{Runbook.severities[@runbook.severity]}"
      end
    end
    h1(class: "font-display text-[36px] leading-[1.05] tracking-tight mt-3") { @runbook.title }
    p(class: "mt-2 text-[14px] text-ink-2 leading-relaxed") { @runbook.summary }
    div(class: "mt-5") do
      raw safe(MarkdownRenderer.render(@draft.body_markdown.to_s))
    end
  end

  def autosave_label
    return "—" unless @draft.autosaved_at
    delta = (Time.current - @draft.autosaved_at).round
    (delta < 60) ? "#{delta}s ago" : "#{(delta / 60).round}m ago"
  end
end
