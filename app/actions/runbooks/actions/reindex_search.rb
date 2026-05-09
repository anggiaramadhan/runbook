module Runbooks
  module Actions
    class ReindexSearch
      extend LightService::Action

      expects :runbook, :draft

      executed do |ctx|
        conn = ActiveRecord::Base.connection
        conn.execute(ActiveRecord::Base.sanitize_sql_array([
          "DELETE FROM runbook_search WHERE runbook_id = ?", ctx.runbook.id
        ]))
        conn.execute(ActiveRecord::Base.sanitize_sql_array([
          "INSERT INTO runbook_search (runbook_id, title, summary, body, tags, owner) VALUES (?, ?, ?, ?, ?, ?)",
          ctx.runbook.id, ctx.runbook.title, ctx.runbook.summary,
          ctx.draft.body_markdown.to_s,
          ctx.runbook.tags.pluck(:name).join(" "),
          ctx.runbook.owner_team&.name.to_s
        ]))
      end
    end
  end
end
