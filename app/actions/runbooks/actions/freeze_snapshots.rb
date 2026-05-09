module Runbooks
  module Actions
    class FreezeSnapshots
      extend LightService::Action

      expects :draft

      executed do |ctx|
        rb = ctx.draft.runbook
        ctx.draft.update!(
          title_snapshot: rb.title,
          summary_snapshot: rb.summary,
          severity_snapshot: Runbook.severities[rb.severity],
          body_html: MarkdownRenderer.render(ctx.draft.body_markdown.to_s)
        )
      end
    end
  end
end
