class SearchController < ApplicationController
  def show
    query = params[:q].to_s
    severity = params[:severity].present? ? params[:severity].to_i : nil
    tag = params[:tag].presence
    owner = params[:owner].presence

    result = Search::QueryOrganizer.call(
      query: query, severity: severity, tag: tag, owner: owner
    )

    render Views::Search::Show.new(
      query: query,
      results: result.results,
      facets: result.facets,
      current_user: Current.user,
      popular_tags: Tag.popular.limit(20),
      applied_severity: severity,
      applied_tag: tag,
      applied_owner: owner
    )
  end
end
