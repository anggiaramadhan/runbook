module Runbooks
  module Actions
    class LoadOrCreateDraft
      extend LightService::Action

      expects :runbook, :actor
      promises :draft

      executed do |ctx|
        ctx.draft = ctx.runbook.latest_draft
        unless ctx.draft
          last_published = ctx.runbook.latest_published
          ctx.draft = ctx.runbook.versions.create!(
            number: (last_published&.number || 0) + 1,
            status: :draft,
            authored_by: ctx.actor,
            body_markdown: last_published&.body_markdown,
            title_snapshot: ctx.runbook.title,
            summary_snapshot: ctx.runbook.summary,
            severity_snapshot: Runbook.severities[ctx.runbook.severity]
          )
        end
      end
    end
  end
end
