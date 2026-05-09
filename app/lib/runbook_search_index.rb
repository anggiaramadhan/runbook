class RunbookSearchIndex
  TABLE = "runbook_search".freeze

  class << self
    def upsert(runbook, version: nil)
      version ||= runbook.published_or_first_version
      delete(runbook.id)
      conn.execute(ActiveRecord::Base.sanitize_sql_array([
        "INSERT INTO #{TABLE} (runbook_id, title, summary, body, tags, owner) " \
        "VALUES (?, ?, ?, ?, ?, ?)",
        runbook.id,
        runbook.title.to_s,
        runbook.summary.to_s,
        version&.body_markdown.to_s,
        runbook.tags.pluck(:name).join(" "),
        runbook.owner_team&.name.to_s
      ]))
    end

    def delete(runbook_id)
      conn.execute(ActiveRecord::Base.sanitize_sql_array([
        "DELETE FROM #{TABLE} WHERE runbook_id = ?", runbook_id
      ]))
    end

    private

    def conn
      ActiveRecord::Base.connection
    end
  end
end
