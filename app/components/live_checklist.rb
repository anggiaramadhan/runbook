# frozen_string_literal: true

class Components::LiveChecklist < Components::Base
  def initialize(run)
    @run = run
  end

  def view_template
    div(id: "live-checklist", class: "mt-12") do
      div(class: "flex items-center justify-between") do
        div(class: "flex items-baseline gap-3") do
          span(class: "font-mono text-[12px] text-ink-3 tracking-wider") { "§ 02" }
          h2(class: "font-display text-[28px] tracking-tight !m-0") { "Live checklist" }
          span(class: "ml-1 inline-flex items-center h-5 px-2 rounded-full bg-[#3F4A2E] text-[#FBF1E8] font-mono text-[10.5px] tracking-wider") { "RUNNING" }
        end
        div(class: "text-[12.5px] text-ink-3") do
          plain "started "
          span(class: "tabular-nums") { helpers.time_ago_in_words(@run.started_at) + " ago" }
          plain " by "
          span(class: "font-medium text-ink-2") { @run.started_by&.initials }
        end
      end

      ul(id: "checklist-#{@run.id}", class: "mt-5 rounded-2xl bg-card border border-rule-2/60 divide-y divide-rule-2/40 overflow-hidden") do
        @run.checklist_items.each { |item| render Components::ChecklistItemRow.new(item) }
      end
    end
  end
end
