module Search
  class QueryOrganizer
    extend LightService::Organizer

    def self.call(query:, severity: nil, tag: nil, owner: nil)
      with(
        query: query.to_s, severity: severity, tag: tag, owner: owner
      ).reduce([
        Actions::ParseQuery,
        Actions::QueryFts,
        Actions::BuildFacets
      ])
    end
  end
end
