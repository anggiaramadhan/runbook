module Runbooks
  module Actions
    class ApplyDraftAttributes
      extend LightService::Action

      expects :draft, :input

      executed do |ctx|
        input = ctx.input
        draft = ctx.draft

        if input.includes?(:body_markdown)
          draft.body_markdown = input.body_markdown
        end
        if input.title.present?
          draft.title_snapshot = input.title
          draft.runbook.title = input.title
        end
        if input.includes?(:summary)
          draft.summary_snapshot = input.summary
          draft.runbook.summary = input.summary
        end
        if input.severity.present?
          level = input.severity_level
          draft.severity_snapshot = level
          draft.runbook.severity = level
        end

        draft.autosaved_at = Time.current
        draft.save!
        draft.runbook.save! if draft.runbook.changed?
      end
    end
  end
end
