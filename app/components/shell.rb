# frozen_string_literal: true

class Components::Shell < Components::Base
  def initialize(active: nil, search_query: nil, current_user: nil, status_text: "All services nominal", popular_tags: [])
    @active = active
    @search_query = search_query
    @current_user = current_user
    @status_text = status_text
    @popular_tags = popular_tags
  end

  def view_template(&block)
    div(class: "min-h-screen flex flex-col") do
      render_topbar
      div(class: "flex-1 flex") do
        render_sidebar
        main(class: "flex-1 min-w-0") do
          yield
        end
      end
    end
  end

  private

  def render_topbar
    header(class: "sticky top-0 z-30 bg-paper border-b border-rule-2/40 backdrop-blur-md") do
      div(class: "flex items-center h-16 px-6 gap-6") do
        a(href: helpers.root_path, class: "flex items-center gap-2 -ml-1") do
          span(class: "h-8 w-8 rounded-md bg-ink text-paper inline-flex items-center justify-center font-display text-base") { "R" }
          span(class: "font-display text-[20px] tracking-tight") { "Runbook" }
          span(class: "text-[11px] font-mono text-ink-3 ml-1") { "v2.4" }
        end

        form(action: helpers.search_path, method: "get", class: "flex-1 max-w-2xl") do
          label(class: "flex items-center gap-3 h-10 px-4 rounded-full bg-paper-2/60 ring-1 ring-rule-2/50 hover:ring-rule-2 focus-within:ring-ink/40 transition") do
            render Components::Icon.new(:search, size: 16, klass: "text-ink-3")
            input(
              type: "search", name: "q", value: @search_query,
              placeholder: "Search runbooks, tags, services…",
              class: "flex-1 bg-transparent border-0 outline-none text-[13.5px] placeholder:text-ink-3"
            )
            span(class: "font-mono text-[11px] text-ink-3 px-1.5 py-0.5 rounded bg-paper ring-1 ring-rule-2/60") { "⌘K" }
          end
        end

        div(class: "flex items-center gap-4 ml-auto text-[12.5px]") do
          span(class: "inline-flex items-center gap-1.5 text-ink-2") do
            span(class: "h-1.5 w-1.5 rounded-full bg-sev-3 inline-block")
            plain @status_text
          end
          button(class: "h-9 w-9 grid place-items-center rounded-full hover:bg-paper-2/70 text-ink-2", aria_label: "Notifications") do
            render Components::Icon.new(:bell)
          end
          render Components::Avatar.new(@current_user, size: 32) if @current_user
        end
      end
    end
  end

  def render_sidebar
    aside(class: "w-60 shrink-0 px-6 pt-8 pb-12 text-[13px]") do
      nav_section "Browse"
      ul(class: "space-y-0.5 mt-2") do
        nav_item :all, label: "All runbooks", icon: :book, count: 147, href: helpers.root_path
        nav_item :mine, label: "Mine", icon: :user_circle, count: 12
        nav_item :starred, label: "Starred", icon: :star, count: 8
        nav_item :recent, label: "Recently viewed", icon: :clock, count: nil
        nav_item :drafts, label: "Drafts", icon: :document, count: 3
        nav_item :archive, label: "Archive", icon: :archive, count: nil
      end

      div(class: "mt-9") do
        div(class: "flex items-center justify-between") do
          render_section_label "Tags"
          a(href: "#", class: "text-[11px] text-ink-3 hover:text-ink") { "Edit" }
        end
        ul(class: "space-y-0.5 mt-2") do
          @popular_tags.first(6).each do |t|
            li do
              a(href: helpers.search_path(tag: t.slug), class: "flex items-center justify-between rounded-md px-2 h-8 hover:bg-paper-2/60") do
                div(class: "flex items-center gap-2") do
                  span(class: "h-2.5 w-2.5 rounded-[3px] inline-block",
                    style: "background: #{Components::TagPill::DOT_COLORS[t.name] || "#A85B1F"}")
                  span { t.name }
                end
                span(class: "text-ink-3 tabular-nums") { t.runbooks_count.to_s }
              end
            end
          end
          if @popular_tags.size > 6
            li(class: "px-2 pt-1") { a(href: helpers.tags_path, class: "text-[12px] text-ink-3 hover:text-ink") { "Show #{@popular_tags.size - 6} more" } }
          end
        end
      end

      div(class: "mt-9") do
        render_section_label "Severity"
        ul(class: "space-y-0.5 mt-2") do
          [
            [1, "Critical", 9],
            [2, "High", 22],
            [3, "Routine", 116]
          ].each do |sev, label, count|
            li do
              a(href: helpers.root_path(severity: sev), class: "flex items-center justify-between rounded-md px-2 h-8 hover:bg-paper-2/60") do
                div(class: "flex items-center gap-2") do
                  render Components::SeverityBadge.new(sev, size: :xs)
                  span { label }
                end
                span(class: "text-ink-3 tabular-nums") { count.to_s }
              end
            end
          end
        end
      end
    end
  end

  def nav_section(label)
    render_section_label(label)
  end

  def render_section_label(label)
    div(class: "text-[10.5px] uppercase tracking-[0.18em] text-ink-3 font-medium") { label }
  end

  def nav_item(key, label:, icon:, count:, href: "#")
    is_active = @active == key
    li do
      a(
        href: href,
        class: "flex items-center justify-between rounded-md px-2 h-9 #{is_active ? "bg-ink text-paper" : "text-ink-2 hover:bg-paper-2/60"}"
      ) do
        div(class: "flex items-center gap-2.5") do
          render Components::Icon.new(icon, size: 16)
          span { label }
        end
        if count
          span(class: "tabular-nums text-[12px] #{is_active ? "text-paper/70" : "text-ink-3"}") { count.to_s }
        end
      end
    end
  end
end
