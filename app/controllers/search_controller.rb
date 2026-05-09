class SearchController < ApplicationController
  def show
    query = params[:q].to_s
    severity = params[:severity].present? ? params[:severity].to_i : nil
    tag = params[:tag].presence
    owner = params[:owner].presence

    result = Search::QueryOrganizer.call(
      query: query, severity: severity, tag: tag, owner: owner
    )

    presenters = result.results.map do |row|
      SearchResultPresenter.new(runbook: row[:runbook], score: row[:score], snippet: row[:snippet])
    end

    render Views::Search::Show.new(
      query: query,
      results: presenters,
      facets: result.facets,
      current_user: Current.user,
      popular_tags: Tag.popular.limit(20),
      total_runbook_count: Runbook.count,
      total_tag_count: Tag.count,
      taxonomy_tags: Tag.popular.limit(14),
      applied_severity: severity,
      applied_tag: tag,
      applied_owner: owner
    )
  end
end
