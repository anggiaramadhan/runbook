class CreateRunbookSearch < ActiveRecord::Migration[8.1]
  def up
    execute <<~SQL
      CREATE VIRTUAL TABLE runbook_search USING fts5(
        runbook_id UNINDEXED,
        title,
        summary,
        body,
        tags,
        owner,
        tokenize = 'porter unicode61'
      );
    SQL
  end

  def down
    execute "DROP TABLE IF EXISTS runbook_search;"
  end
end
