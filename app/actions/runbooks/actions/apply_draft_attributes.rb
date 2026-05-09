module Runbooks
  module Actions
    class ApplyDraftAttributes
      extend LightService::Action

      expects :draft, :attrs

      executed do |ctx|
        attrs = ctx.attrs.to_h.symbolize_keys

        if attrs.key?(:body_markdown)
          ctx.draft.body_markdown = attrs[:body_markdown]
        end
        if attrs[:title].present?
          ctx.draft.title_snapshot = attrs[:title]
          ctx.draft.runbook.title = attrs[:title]
        end
        if attrs.key?(:summary)
          ctx.draft.summary_snapshot = attrs[:summary]
          ctx.draft.runbook.summary = attrs[:summary]
        end
        if attrs[:severity].present?
          ctx.draft.severity_snapshot = Runbook.severities[attrs[:severity].to_s] || attrs[:severity].to_i
          ctx.draft.runbook.severity = ctx.draft.severity_snapshot
        end

        ctx.draft.autosaved_at = Time.current
        ctx.draft.save!
        ctx.draft.runbook.save! if ctx.draft.runbook.changed?
      end
    end
  end
end
