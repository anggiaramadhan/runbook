module Runs
  class StartOrganizer
    extend LightService::Organizer

    def self.call(runbook:, actor:)
      with(runbook: runbook, actor: actor).reduce([
        Actions::LoadPublishedVersion,
        Actions::CreateRun,
        Actions::SeedChecklistFromMarkdown
      ])
    end
  end
end
