class RunbooksController < ApplicationController
  def index
    filter = Runbooks::IndexFilter.new(params)
    runbooks = filter.scope.to_a
    owner_data = runbooks.to_h { |r| [r.id, owner_data_for(r)] }

    render Views::Runbooks::Index.new(
      runbooks: runbooks,
      filter: filter,
      owner_data: owner_data,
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
    recent_versions = runbook.versions.where(status: RunbookVersion.statuses[:published]).ordered.limit(3).to_a

    render Views::Runbooks::Show.new(
      runbook: runbook,
      version: version,
      presenter: RunbookVersionPresenter.new(version),
      current_user: Current.user,
      popular_tags: Tag.popular.limit(20),
      recent_versions: recent_versions,
      total_versions: runbook.versions.size,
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

  private

  def owner_data_for(runbook)
    team_users = runbook.owner_team&.users.to_a
    author = runbook.current_version&.authored_by
    visible = ([author] + team_users).compact.uniq
    extra = [team_users.size - 1, 0].max
    {owners: visible, extra: extra}
  end
end
