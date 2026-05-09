class ChecklistItemsController < ApplicationController
  def update
    item = ChecklistItem.find(params[:id])

    case params[:status]
    when "complete"
      Runs::Actions::CompleteStep.execute(item: item)
    when "skipped"
      Runs::Actions::SkipStep.execute(item: item, note: params[:note])
    when "in_progress"
      Runs::Actions::StartStep.execute(item: item)
    end

    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "checklist-item-#{item.id}",
          Components::ChecklistItemRow.new(item).call
        )
      end
      format.html { redirect_to runbook_path(item.run.runbook) }
    end
  end
end
