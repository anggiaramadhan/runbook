# frozen_string_literal: true

class Views::Runbooks::Show < Views::Base
  def initialize(runbook:, version:, current_user:, popular_tags:, mode: :read, run: nil, related_runbooks: [])
    @runbook = runbook
    @version = version
    @current_user = current_user
    @popular_tags = popular_tags
    @mode = mode
    @run = run
    @related_runbooks = related_runbooks
  end

  def view_template
    render Components::Shell.new(
      active: :all,
      current_user: @current_user,
      popular_tags: @popular_tags
    ) do
      div(class: "px-12 pt-6 pb-20 max-w-[1240px]") do
        render_breadcrumb_bar
        div(class: "grid grid-cols-[1fr_300px] gap-12 mt-6") do
          div(class: "min-w-0") do
            render_header_block
            render_meta_row
            render Components::RunbookContent.new(@version)
            render Components::LiveChecklist.new(@run) if @run&.status_running?
          end
          aside(class: "pt-1") do
            render_on_this_page
            render_recent_versions
            render_related_runbooks
            render_stuck_card
          end
        end
      end
    end
  end

  private

  def render_breadcrumb_bar
    div(class: "flex items-center justify-between text-[13px]") do
      div(class: "flex items-center gap-2 text-ink-3") do
        a(href: helpers.root_path, class: "inline-flex items-center gap-1 hover:text-ink") do
          render Components::Icon.new(:chevron_left, size: 14)
          plain "Library"
        end
        span(class: "text-rule-2") { "/" }
        primary_tag = @runbook.tags.first
        if primary_tag
          a(href: helpers.search_path(tag: primary_tag.slug), class: "hover:text-ink capitalize") { primary_tag.name }
          span(class: "text-rule-2") { "/" }
        end
        span(class: "text-ink") { @runbook.title }
      end
      div(class: "flex items-center gap-3 text-ink-3 font-mono text-[11.5px] tracking-wider") do
        span { "DOC.RB-#{(@runbook.id * 17 + 8000).to_s.rjust(4, "0")}" }
        a(href: "#", class: "inline-flex items-center gap-1 hover:text-ink") do
          render Components::Icon.new(:chevron_left, size: 12)
          plain "Prev"
        end
        a(href: "#", class: "inline-flex items-center gap-1 hover:text-ink") do
          plain "Next"
          render Components::Icon.new(:chevron_right, size: 12)
        end
      end
    end
  end

  def render_header_block
    div do
      div(class: "flex items-center gap-1.5 flex-wrap") do
        @runbook.tags.first(3).each { |t| render Components::TagPill.new(t.name) }
        render_severity_chip
      end
      h1(class: "font-display text-[56px] leading-[1.05] tracking-tight mt-4") { @runbook.title }
      p(class: "mt-3 text-[15px] text-ink-2 leading-relaxed max-w-[680px]") { @runbook.summary }
    end
  end

  def render_severity_chip
    sev = @runbook.severity_label
    word = case @runbook.severity
    when "critical" then "CRITICAL"
    when "high" then "HIGH"
    when "routine" then "ROUTINE"
    end
    span(class: "inline-flex items-center gap-1.5 rounded-full bg-[#7A1F1F] text-[#FBF1E8] px-3 h-6 font-mono text-[11px] tracking-wider") do
      span(class: "font-semibold") { "SEV #{sev[1]}" }
      span(class: "opacity-60") { "·" }
      span { word }
    end
  end

  def render_meta_row
    last_run = @runbook.runs.latest.first
    author = @version.authored_by

    div(class: "flex items-center gap-8 mt-6 text-[13px]") do
      meta_item("Owner") do
        div(class: "flex items-center gap-2") do
          render Components::Avatar.new(author, size: 26)
          div do
            div(class: "font-medium") { author&.name }
            div(class: "text-[11.5px] text-ink-3") { @runbook.owner_team&.name&.downcase }
          end
        end
      end
      meta_item("Updated") do
        div(class: "font-medium") { time_ago_in_words(@runbook.updated_at) + " ago" }
        div(class: "text-[11.5px] text-ink-3") { "by #{author&.name}" }
      end
      meta_item("Version") do
        div(class: "font-mono") { "v#{@version.number}" }
        div(class: "text-[11.5px] text-ink-3") { "#{@runbook.runs_count} runs" }
      end
      meta_item("Last run") do
        if last_run
          div(class: "font-medium") { time_ago_in_words(last_run.started_at) + " ago" }
          div(class: "text-[11.5px] text-ink-3") { last_run.status_running? ? "running" : last_run.status }
        else
          div(class: "text-ink-3") { "—" }
        end
      end
      div(class: "ml-auto flex items-center gap-2") do
        render_run_mode_toggle
        action_button(:edit, helpers.edit_runbook_path(@runbook))
        action_button(:link)
        action_button(:history)
        action_button(:dots)
      end
    end
  end

  def meta_item(label, &block)
    div do
      div(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { label }
      div(class: "mt-1") { yield }
    end
  end

  def render_run_mode_toggle
    on = @run&.status_running?
    a(
      href: helpers.runbook_runs_path(@runbook),
      data: {turbo_method: :post},
      class: "inline-flex items-center gap-2 h-8 px-3 rounded-full text-[12px] font-medium #{on ? "bg-[#3F4A2E] text-[#FBF1E8]" : "bg-paper-2 text-ink-2 hover:bg-paper-2"}"
    ) do
      span(class: "inline-flex items-center justify-center w-4 h-4 rounded-full #{on ? "bg-[#FBF1E8] text-[#3F4A2E]" : "bg-ink/10"}") do
        render Components::Icon.new(:play, size: 10)
      end
      plain(on ? "Run mode is on" : "Start run mode")
    end
  end

  def action_button(icon, href = "#")
    a(href: href, class: "h-8 w-8 grid place-items-center rounded-md ring-1 ring-rule-2 bg-paper-2/40 hover:bg-paper-2 text-ink-2") do
      render Components::Icon.new(icon, size: 14)
    end
  end

  def render_on_this_page
    sections = ["Prerequisites", "Environment", "Escalation", "Procedure"]
    sub = ["Drain reads", "Promote standby", "Verify and close"]

    div(class: "rounded-xl bg-paper-2/30 ring-1 ring-rule-2/40 p-4") do
      div(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { "On this page" }
      ul(class: "mt-2 space-y-1.5 text-[13px]") do
        sections.each_with_index do |s, i|
          li(class: (i == 3) ? "font-semibold text-ink" : "text-ink-2 hover:text-ink") do
            a(href: "##{s.downcase}", class: "block py-0.5") { s }
          end
        end
        sub.each do |s|
          li(class: "ml-3 text-ink-3 hover:text-ink-2 text-[12.5px]") do
            a(href: "##{s.parameterize}") { s }
          end
        end
        li(class: "text-ink-2 hover:text-ink mt-1") { a(href: "#live-checklist") { "Live checklist" } }
      end
    end
  end

  def render_recent_versions
    versions = @runbook.versions.where(status: RunbookVersion.statuses[:published]).ordered.limit(3)
    div(class: "mt-6") do
      div(class: "flex items-center justify-between") do
        div(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { "Recent versions" }
        a(href: "#", class: "text-[11.5px] text-ink-3 hover:text-ink") { "View all #{@runbook.versions.count}" }
      end
      ul(class: "mt-3 space-y-3 text-[13px]") do
        versions.each do |v|
          li(class: "flex items-start gap-3") do
            span(class: "shrink-0 inline-flex items-center justify-center h-6 w-9 rounded-md bg-paper-2 text-ink-2 font-mono text-[11px]") { "v#{v.number}" }
            div(class: "min-w-0") do
              div(class: "font-medium truncate") { v.summary_snapshot.presence || v.title_snapshot }
              div(class: "text-[11.5px] text-ink-3") { "#{v.authored_by&.name&.split&.first || "—"} · #{time_ago_in_words(v.published_at)} ago" }
            end
          end
        end
      end
    end
  end

  def render_related_runbooks
    div(class: "mt-6") do
      div(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { "Related runbooks" }
      ul(class: "mt-3 space-y-3 text-[13px]") do
        @related_runbooks.first(3).each do |r|
          li(class: "flex items-start gap-3") do
            render Components::SeverityBadge.new(r.severity_label, size: :xs)
            div(class: "min-w-0") do
              a(href: helpers.runbook_path(r), class: "font-medium hover:underline") { r.title }
              div(class: "text-[11.5px] text-ink-3") { r.tags.first(2).map(&:name).join(" · ") }
            end
          end
        end
      end
    end
  end

  def render_stuck_card
    div(class: "mt-7 rounded-xl bg-ink text-paper p-4") do
      div(class: "font-display text-[18px]") { "Stuck on a step?" }
      p(class: "mt-2 text-[12.5px] text-paper-2/80 leading-relaxed") { "Drop a question in #ops-runbooks. The author and most-recent runner are pinged automatically." }
      a(href: "#", class: "inline-flex items-center gap-1 mt-3 text-[#D9C58E] font-medium text-[13px]") do
        plain "Open thread"
        render Components::Icon.new(:chevron_right, size: 12)
      end
    end
  end

  def time_ago_in_words(t)
    helpers.time_ago_in_words(t) if t
  end
end
