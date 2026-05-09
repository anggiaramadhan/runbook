# frozen_string_literal: true

class Views::Runbooks::Index < Views::Base
  def initialize(runbooks:, current_user:, popular_tags:, total_count:, owner_count:, sort:, applied_filters: [], view_mode: :rows)
    @runbooks = runbooks
    @current_user = current_user
    @popular_tags = popular_tags
    @total_count = total_count
    @owner_count = owner_count
    @sort = sort
    @applied_filters = applied_filters
    @view_mode = view_mode
  end

  def view_template
    render Components::Shell.new(
      active: :all,
      current_user: @current_user,
      popular_tags: @popular_tags
    ) do
      div(class: "px-12 pt-9 pb-20 max-w-[1180px]") do
        render_breadcrumbs
        render_header
        render_filters
        render_table
      end
    end
  end

  private

  def render_breadcrumbs
    div(class: "text-[11px] uppercase tracking-[0.2em] text-ink-3 font-medium") do
      span { "Library" }
      span(class: "mx-2 text-rule-2") { "/" }
      span { "All runbooks" }
    end
  end

  def render_header
    div(class: "flex items-end justify-between mt-4 gap-6") do
      div(class: "flex items-baseline gap-5") do
        h1(class: "font-display text-[56px] leading-[1.05] tracking-tight") { "Runbooks" }
        div(class: "text-[13px] text-ink-3") do
          span(class: "tabular-nums") { @total_count.to_s }
          plain " documents · "
          span(class: "tabular-nums") { @owner_count.to_s }
          plain " owners"
        end
      end
      div(class: "flex items-center gap-3") do
        render_sort_button
        render_view_toggle
        render_new_button
      end
    end
  end

  def render_sort_button
    div(class: "inline-flex items-center gap-2 h-10 px-4 rounded-full bg-paper-2/60 ring-1 ring-rule-2/50 text-[13px] cursor-pointer") do
      span(class: "text-ink-3") { "Sort" }
      span(class: "font-medium") { sort_label }
      render Components::Icon.new(:chevron_down, size: 14, klass: "text-ink-3")
    end
  end

  def sort_label
    {
      "recent" => "Recently updated",
      "alpha" => "A→Z",
      "runs" => "Most run",
      "starred" => "Most starred"
    }[@sort] || "Recently updated"
  end

  def render_view_toggle
    div(class: "inline-flex items-center h-10 rounded-full bg-paper-2/60 ring-1 ring-rule-2/50 p-1 text-ink-3") do
      a(href: helpers.root_path(view: :rows), class: "h-8 w-8 grid place-items-center rounded-full #{"bg-paper text-ink shadow-sm" if @view_mode == :rows}") do
        render Components::Icon.new(:rows, size: 16)
      end
      a(href: helpers.root_path(view: :grid), class: "h-8 w-8 grid place-items-center rounded-full #{"bg-paper text-ink shadow-sm" if @view_mode == :grid}") do
        render Components::Icon.new(:grid, size: 16)
      end
    end
  end

  def render_new_button
    a(href: "#", class: "inline-flex items-center gap-2 h-10 px-4 rounded-full bg-ink text-paper text-[13px] font-medium hover:opacity-90") do
      render Components::Icon.new(:plus, size: 14)
      plain "New runbook"
    end
  end

  def render_filters
    div(class: "mt-7 flex items-center gap-2 flex-wrap") do
      span(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium mr-2") { "Filtered by" }
      @applied_filters.each do |f|
        render_filter_chip(f[:label_prefix], f[:label], f[:remove_url])
      end
      a(href: "#", class: "inline-flex items-center gap-1.5 h-7 px-3 rounded-full bg-paper-2/40 ring-1 ring-dashed ring-rule-2 text-[12px] text-ink-3 hover:text-ink") do
        render Components::Icon.new(:plus, size: 12)
        plain "Add filter"
      end
      if @applied_filters.any?
        a(href: helpers.root_path, class: "ml-auto text-[12px] text-ink-3 hover:text-ink") { "Clear all" }
      end
    end
  end

  def render_filter_chip(prefix, label, remove_url)
    a(href: remove_url, class: "inline-flex items-center gap-2 h-7 px-3 rounded-full bg-paper-2/70 ring-1 ring-rule-2/60 text-[12px] hover:bg-paper-2") do
      span(class: "text-ink-3") { "#{prefix} is" }
      span(class: "font-medium") { label }
      raw safe(%(<svg viewBox="0 0 12 12" width="11" height="11" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" class="text-ink-3 -mr-0.5"><path d="m3 3 6 6M9 3l-6 6"/></svg>))
    end
  end

  def render_table
    div(class: "mt-5 rounded-2xl border border-rule-2/60 bg-card overflow-hidden") do
      render_table_head
      div do
        @runbooks.each { |r| render Components::RunbookRow.new(r, current_user: @current_user) }
      end
    end
  end

  def render_table_head
    div(
      class: "grid items-center gap-4 px-5 h-10 text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium",
      style: "grid-template-columns: 36px 1fr 240px 130px 130px 32px;"
    ) do
      div { "Sev" }
      div { "Runbook" }
      div { "Tags" }
      div { "Owner" }
      div { "Updated" }
      div
    end
  end
end
