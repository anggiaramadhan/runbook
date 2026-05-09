class RunbooksController < ApplicationController
  def index
    @sort = params[:sort].presence || "recent"
    @view_mode = (params[:view] == "grid") ? :grid : :rows

    scope = Runbook.includes(:owner_team, :tags, current_version: :authored_by)
      .with_severity(severity_param)
      .with_tag(tag_param&.id)
      .owned_by(team_param&.id)

    scope = case @sort
    when "alpha" then scope.alphabetical
    when "runs" then scope.most_run
    when "starred" then scope.starred_first
    else scope.recently_updated
    end

    runbooks = scope.to_a
    popular_tags = Tag.popular.limit(20)

    render Views::Runbooks::Index.new(
      runbooks: runbooks,
      current_user: Current.user,
      popular_tags: popular_tags,
      total_count: runbooks.size,
      owner_count: runbooks.map(&:owner_team_id).compact.uniq.size,
      sort: @sort,
      view_mode: @view_mode,
      applied_filters: applied_filters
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
    result = Runbooks::UpdateDraftOrganizer.call(runbook: runbook, attrs: {}, actor: Current.user)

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

  def severity_param
    return nil if params[:severity].blank?
    params[:severity].to_i
  end

  def tag_param
    return nil if params[:tag].blank?
    Tag.find_by(slug: params[:tag])
  end

  def team_param
    return nil if params[:owner].blank?
    Team.find_by(slug: params[:owner])
  end

  def applied_filters
    filters = []
    if (sev = severity_param)
      filters << {
        label_prefix: "severity",
        label: {1 => "Critical", 2 => "High", 3 => "Routine"}[sev],
        remove_url: helpers.url_for(request.params.except(:severity).merge(only_path: true))
      }
    end
    if (tag = tag_param)
      filters << {
        label_prefix: "tag",
        label: tag.name,
        remove_url: helpers.url_for(request.params.except(:tag).merge(only_path: true))
      }
    end
    if (team = team_param)
      filters << {
        label_prefix: "owner",
        label: team.name,
        remove_url: helpers.url_for(request.params.except(:owner).merge(only_path: true))
      }
    end
    filters
  end
end
