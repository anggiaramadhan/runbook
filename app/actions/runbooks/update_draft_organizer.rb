module Runbooks
  class UpdateDraftOrganizer
    extend LightService::Organizer

    def self.call(runbook:, actor:, input: DraftInput.empty)
      with(runbook: runbook, input: input, actor: actor).reduce([
        Actions::LoadOrCreateDraft,
        Actions::ApplyDraftAttributes
      ])
    end
  end
end
