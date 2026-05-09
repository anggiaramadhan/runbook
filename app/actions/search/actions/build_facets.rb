module Search
  module Actions
    class BuildFacets
      extend LightService::Action

      expects :results
      promises :facets

      executed do |ctx|
        runbooks = ctx.results.map { |r| r[:runbook] }
        ctx.facets = {
          severity: runbooks.group_by(&:severity).transform_values(&:count),
          tags: Tag.popular.limit(8).to_a,
          owners: Team.includes(:runbooks).all
        }
      end
    end
  end
end
