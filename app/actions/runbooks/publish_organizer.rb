module Runbooks
  class PublishOrganizer
    extend LightService::Organizer

    def self.call(runbook:, actor:)
      with(runbook: runbook, actor: actor).reduce([
        Actions::LoadDraftForPublish,
        Actions::ValidatePublishable,
        Actions::FreezeSnapshots,
        Actions::PromoteVersion,
        Actions::ReindexSearch
      ])
    end
  end
end
