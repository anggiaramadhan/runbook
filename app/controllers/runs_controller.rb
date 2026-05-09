class RunsController < ApplicationController
  def create
    runbook = Runbook.find_by!(slug: params[:runbook_id])
    result = Runs::StartOrganizer.call(runbook: runbook, actor: Current.user)

    if result.success?
      redirect_to runbook_path(runbook), notice: "Run mode started."
    else
      redirect_to runbook_path(runbook), alert: result.message
    end
  end
end
