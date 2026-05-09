# frozen_string_literal: true

class Views::Search::Show < Views::Base
  def initialize(query:, results:, facets:, current_user:, popular_tags:, total_runbook_count:, total_tag_count:, taxonomy_tags:, applied_severity: nil, applied_tag: nil, applied_owner: nil)
    @query = query
    @results = results
    @facets = facets
    @current_user = current_user
    @popular_tags = popular_tags
    @total_runbook_count = total_runbook_count
    @total_tag_count = total_tag_count
    @taxonomy_tags = taxonomy_tags
    @applied_severity = applied_severity
    @applied_tag = applied_tag
    @applied_owner = applied_owner
  end

  def view_template
    render Components::Shell.new(
      active: nil,
      search_query: @query,
      current_user: @current_user,
      popular_tags: @popular_tags
    ) do
      div(class: "px-12 pt-6 pb-20 max-w-[1320px]") do
        render_topbar
        render_search_box
        div(class: "grid grid-cols-[220px_1fr] gap-10 mt-10") do
          render_facets
          render_results
        end
      end
    end
  end

  private

  def render_topbar
    div(class: "flex items-center justify-between text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") do
      div do
        span { "Discover" }
        span(class: "mx-2 text-rule-2") { "·" }
        span { "#{@total_runbook_count} runbooks" }
        span(class: "mx-2 text-rule-2") { "·" }
        span { "24 services" }
      end
      div(class: "text-ink-3") do
        plain "indexed 4 min ago"
      end
    end
  end

  def render_search_box
    form(action: helpers.search_path, method: "get", class: "mt-4") do
      div(class: "flex items-center gap-3 h-14 px-5 rounded-2xl bg-card border border-rule-2/60") do
        render Components::Icon.new(:search, size: 18, klass: "text-ink-3")
        input(
          type: "search", name: "q", value: @query,
          placeholder: "Search runbooks, tags, services…",
          class: "flex-1 bg-transparent border-0 outline-none font-display text-[24px] tracking-tight"
        )
        button(
          type: "button",
          class: "inline-flex items-center gap-2 h-9 px-3.5 rounded-md bg-paper-2 ring-1 ring-rule-2 text-[12.5px]"
        ) do
          render Components::Icon.new(:sliders, size: 13)
          plain "Filters · #{filter_count}"
        end
        button(
          type: "submit",
          class: "inline-flex items-center gap-2 h-9 px-4 rounded-md bg-ink text-paper text-[12.5px] font-medium"
        ) do
          span(class: "font-mono") { "⌘ ↵" }
          plain "Run search"
        end
      end
    end
    div(class: "flex items-center gap-2 mt-3 text-[12.5px] text-ink-3") do
      span(class: "uppercase tracking-[0.18em] text-[10.5px] mr-1") { "Try" }
      ["restart redis primary", "stripe webhook signing key rotation", "how do we drain CDN edge"].each do |q|
        a(href: helpers.search_path(q: q), class: "inline-flex items-center gap-1.5 h-7 px-3 rounded-full bg-paper-2/60 ring-1 ring-rule-2/50 hover:bg-paper-2") do
          render Components::Icon.new(:refresh, size: 11)
          plain q
        end
      end
      span(class: "ml-auto font-mono text-[11px]") { "supports tag:, owner:, sev<=2" }
    end
  end

  def render_facets
    div(class: "space-y-6") do
      facet_block "Severity" do
        [
          [1, "Critical", @facets[:severity]["critical"] || 0],
          [2, "High", @facets[:severity]["high"] || 0],
          [3, "Routine", @facets[:severity]["routine"] || 0]
        ].each do |sev, label, count|
          a(href: helpers.search_path(q: @query, severity: sev), class: "flex items-center justify-between h-7 px-2 rounded-md hover:bg-paper-2/50 #{"bg-paper-2/70" if @applied_severity == sev}") do
            div(class: "flex items-center gap-2") do
              span(class: "h-3.5 w-3.5 rounded-[3px] inline-block ring-1 #{(@applied_severity == sev) ? "bg-ink ring-ink" : "bg-card ring-rule-2"}")
              render Components::SeverityBadge.new(sev, size: :xs)
              span(class: "text-[12.5px]") { label }
            end
            span(class: "text-ink-3 tabular-nums text-[12px]") { count.to_s }
          end
        end
      end

      facet_block "Tag" do
        @facets[:tags].each do |tag|
          a(href: helpers.search_path(q: @query, tag: tag.slug), class: "flex items-center justify-between h-7 px-2 rounded-md hover:bg-paper-2/50 #{"bg-paper-2/70" if @applied_tag == tag.slug}") do
            div(class: "flex items-center gap-2") do
              span(class: "h-3.5 w-3.5 rounded-[3px] inline-block ring-1 #{(@applied_tag == tag.slug) ? "bg-ink ring-ink" : "bg-card ring-rule-2"}")
              span(class: "h-2 w-2 rounded-[2px] inline-block", style: "background: #{Components::TagPill::DOT_COLORS[tag.name] || "#A85B1F"}")
              span(class: "text-[12.5px]") { tag.name }
            end
            span(class: "text-ink-3 tabular-nums text-[12px]") { tag.runbooks_count.to_s }
          end
        end
      end

      facet_block "Owner" do
        @facets[:owners].first(4).each do |team|
          a(href: helpers.search_path(q: @query, owner: team.slug), class: "flex items-center justify-between h-7 px-2 rounded-md hover:bg-paper-2/50 #{"bg-paper-2/70" if @applied_owner == team.slug}") do
            div(class: "flex items-center gap-2") do
              span(class: "h-3.5 w-3.5 rounded-[3px] inline-block ring-1 #{(@applied_owner == team.slug) ? "bg-ink ring-ink" : "bg-card ring-rule-2"}")
              span(class: "text-[12.5px]") { team.name }
            end
            span(class: "text-ink-3 tabular-nums text-[12px]") { team.runbooks.size.to_s }
          end
        end
      end

      facet_block "Last updated" do
        ["Past 7 days", "Past 30 days", "Past quarter"].each do |label|
          div(class: "flex items-center gap-2 h-7 px-2 text-[12.5px] text-ink-2") do
            span(class: "h-3.5 w-3.5 rounded-[3px] inline-block bg-card ring-1 ring-rule-2")
            span { label }
          end
        end
      end
    end
  end

  def facet_block(title, &block)
    div do
      div(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium mb-1") { title }
      div(class: "space-y-0.5") { yield }
    end
  end

  def render_results
    div do
      div(class: "flex items-baseline justify-between") do
        div(class: "flex items-baseline gap-3") do
          h1(class: "font-display text-[40px] leading-none tracking-tight") { "#{@results.size} results" }
          if @query.present?
            div(class: "text-[12.5px] text-ink-3") do
              span { "for #{@query}" }
              breakdown = []
              breakdown << "tag:#{@applied_tag}" if @applied_tag
              breakdown << "sev:#{@applied_severity}" if @applied_severity
              breakdown << "owner:#{@applied_owner}" if @applied_owner
              if breakdown.any?
                span(class: "ml-1") { "· #{breakdown.join(", ")}" }
              end
            end
          end
        end
        div(class: "inline-flex items-center gap-2 h-8 px-3.5 rounded-full bg-paper-2/60 ring-1 ring-rule-2/50 text-[12.5px]") do
          span(class: "text-ink-3") { "Sort" }
          span(class: "font-medium") { "Best match" }
          render Components::Icon.new(:chevron_down, size: 12, klass: "text-ink-3")
        end
      end

      div(class: "mt-5 space-y-4") do
        @results.each { |r| render Components::SearchResultCard.new(r) }
      end

      render_taxonomy_footer
    end
  end

  def render_taxonomy_footer
    return if @results.empty?
    div(class: "mt-10 rounded-2xl bg-paper-2/30 ring-1 ring-rule-2/40 p-5") do
      div(class: "flex items-center justify-between") do
        span(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { "Browse all #{@total_tag_count} tags" }
        a(href: "#", class: "text-[12.5px] text-ink-3 hover:text-ink") { "Edit taxonomy" }
      end
      div(class: "mt-3 flex flex-wrap gap-1.5") do
        @taxonomy_tags.each do |t|
          render Components::TagPill.new(t.name, count: t.runbooks_count, size: :lg, href: helpers.search_path(tag: t.slug))
        end
        if @total_tag_count > @taxonomy_tags.size
          a(href: "#", class: "inline-flex items-center h-7 px-3 rounded-full text-[12px] text-ink-3 hover:text-ink") { "+ #{@total_tag_count - @taxonomy_tags.size} more" }
        end
      end
    end
  end

  def filter_count
    [@applied_severity, @applied_tag, @applied_owner].compact.count + 1
  end
end
