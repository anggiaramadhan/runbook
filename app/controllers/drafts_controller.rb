class DraftsController < ApplicationController
  def update
    runbook = Runbook.find_by!(slug: params[:runbook_id])
    input = Runbooks::DraftInput.from_params(params)
    result = Runbooks::UpdateDraftOrganizer.call(runbook: runbook, input: input, actor: Current.user)

    respond_to do |format|
      format.turbo_stream do
        preview_html = Components::PreviewPane.new(
          runbook: runbook,
          presenter: RunbookVersionPresenter.new(result.draft)
        ).call
        render turbo_stream: turbo_stream.replace("live_preview", preview_html)
      end
      format.html { redirect_to edit_runbook_path(runbook) }
    end
  end
end
