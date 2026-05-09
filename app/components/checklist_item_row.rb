# frozen_string_literal: true

class Components::ChecklistItemRow < Components::Base
  STATUS_BG = {
    "pending" => "bg-card",
    "in_progress" => "bg-[#FBF8EF]",
    "complete" => "bg-[#F1EBDA]/70",
    "skipped" => "bg-[#F1EBDA]/40"
  }.freeze

  def initialize(item)
    @item = item
  end

  def view_template
    li(id: "checklist-item-#{@item.id}", class: "flex items-start gap-4 px-5 py-4 #{STATUS_BG[@item.status]}") do
      checkbox
      div(class: "flex-1 min-w-0") do
        div(class: "flex items-start justify-between gap-4") do
          div(class: "flex items-center gap-2") do
            h4(class: "font-semibold text-[14px] #{@item.status_complete? ? "text-ink-2" : "text-ink"}") { @item.title }
            if @item.status_in_progress?
              span(class: "inline-flex items-center h-5 px-2 rounded-full bg-[#A85B1F] text-[#FBF1E8] font-mono text-[10.5px] tracking-wider") { "IN PROGRESS" }
            end
          end
          span(class: "text-[11.5px] text-ink-3 tabular-nums shrink-0") { @item.estimate.presence || timestamp }
        end
        if @item.detail.present?
          p(class: "mt-1 text-[12.5px] text-ink-2 leading-relaxed") { @item.detail }
        end
        if @item.note.present?
          p(class: "mt-1 text-[12.5px] text-ink-3") { @item.note }
        end
        if @item.status_in_progress?
          render_actions
        end
      end
    end
  end

  private

  def checkbox
    case @item.status
    when "complete"
      raw safe(%(<span class="mt-0.5 h-[20px] w-[20px] rounded-md bg-[#3F4A2E] grid place-items-center text-[#FBF1E8] shrink-0"><svg viewBox="0 0 14 14" width="13" height="13" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="m3 7 3 3 5-6"/></svg></span>))
    when "in_progress"
      raw safe(%(<span class="mt-0.5 h-[20px] w-[20px] rounded-md bg-[#A85B1F] grid place-items-center text-[#FBF1E8] shrink-0"><span class="block h-2 w-2 bg-current"></span></span>))
    when "skipped"
      raw safe(%(<span class="mt-0.5 h-[20px] w-[20px] rounded-md bg-paper-2 grid place-items-center text-ink-3 shrink-0">—</span>))
    else
      raw safe(%(<span class="mt-0.5 h-[20px] w-[20px] rounded-md bg-card ring-1 ring-rule-2 shrink-0"></span>))
    end
  end

  def render_actions
    div(class: "mt-3 flex items-center gap-2") do
      action_button("Mark complete", :check, primary: true,
        href: helpers.run_checklist_item_path(@item.run_id, @item, status: "complete"))
      action_button("Skip with note", :edit,
        href: helpers.run_checklist_item_path(@item.run_id, @item, status: "skipped"))
    end
  end

  def action_button(label, icon, primary: false, href: "#")
    a(
      href: href, data: {turbo_method: :patch},
      class: "inline-flex items-center gap-1.5 h-8 px-3 rounded-md text-[12.5px] font-medium #{primary ? "bg-ink text-paper" : "bg-paper-2 text-ink-2 ring-1 ring-rule-2"}"
    ) do
      render Components::Icon.new(icon, size: 13)
      plain label
    end
  end

  def timestamp
    @item.completed_at ? @item.completed_at.strftime("%H:%M PT") : ""
  end
end
