module Runbooks
  class UpdateDraftOrganizer
    extend LightService::Organizer

    def self.call(runbook:, attrs:, actor:)
      with(runbook: runbook, attrs: attrs, actor: actor).reduce([
        Actions::LoadOrCreateDraft,
        Actions::ApplyDraftAttributes,
        Actions::RenderPreviewHtml
      ])
    end
  end
end
