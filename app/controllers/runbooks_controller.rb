class RunbooksController < ApplicationController
  def index
    filter = Runbooks::IndexFilter.new(params)
    runbooks = filter.scope.to_a

    render Views::Runbooks::Index.new(
      runbooks: runbooks,
      filter: filter,
      current_user: Current.user,
      popular_tags: Tag.popular.limit(20),
      total_count: runbooks.size,
      owner_count: runbooks.map(&:owner_team_id).compact.uniq.size
    )
  end

  def show
    runbook = Runbook.includes(:tags, :owner_team, versions: :authored_by).find_by!(slug: params[:id])
    version = runbook.published_or_first_version

    related = Runbook
      .joins(:runbook_tags)
      .where(runbook_tags: {tag_id: runbook.tag_ids})
      .where.not(id: runbook.id)
      .distinct
      .limit(3)

    active_run = runbook.runs.where(status: Run.statuses[:running]).order(started_at: :desc).first

    render Views::Runbooks::Show.new(
      runbook: runbook,
      version: version,
      presenter: RunbookVersionPresenter.new(version),
      current_user: Current.user,
      popular_tags: Tag.popular.limit(20),
      run: active_run,
      related_runbooks: related
    )
  end

  def edit
    runbook = Runbook.find_by!(slug: params[:id])
    result = Runbooks::UpdateDraftOrganizer.call(runbook: runbook, actor: Current.user)

    render Views::Runbooks::Edit.new(
      runbook: runbook,
      draft: result.draft,
      presenter: RunbookVersionPresenter.new(result.draft),
      current_user: Current.user,
      popular_tags: Tag.popular.limit(20)
    )
  end

  def publish
    runbook = Runbook.find_by!(slug: params[:id])
    result = Runbooks::PublishOrganizer.call(runbook: runbook, actor: Current.user)
    if result.success?
      redirect_to runbook_path(runbook), notice: "Published v#{runbook.reload.current_version.number}."
    else
      redirect_to edit_runbook_path(runbook), alert: result.message
    end
  end
end
