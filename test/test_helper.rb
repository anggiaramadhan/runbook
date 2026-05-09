ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

# FTS5 virtual table can't be represented in db/schema.rb; recreate it on every test run
# by replaying the migration against the test database.
ActiveRecord::Base.connection.execute(<<~SQL)
  CREATE VIRTUAL TABLE IF NOT EXISTS runbook_search USING fts5(
    runbook_id UNINDEXED,
    title,
    summary,
    body,
    tags,
    owner,
    tokenize = 'porter unicode61'
  );
SQL

module ActiveSupport
  class TestCase
    parallelize(workers: 1)

    def make_team(name = "Platform")
      Team.create!(name: "#{name} #{SecureRandom.hex(2)}")
    end

    def make_user(team = nil)
      User.create!(name: "Test User", email: "test#{SecureRandom.hex(4)}@example.com", initials: "TU", team: team || make_team)
    end

    def make_runbook(severity: :routine, body: "## Procedure\n### 01. Step one\nDo a thing.")
      team = make_team
      user = make_user(team)
      rb = Runbook.create!(
        title: "RB #{SecureRandom.hex(2)}",
        summary: "summary",
        severity: severity,
        owner_team: team,
        runs_count: 0
      )
      v = rb.versions.create!(
        number: 1, status: :published,
        body_markdown: body,
        title_snapshot: rb.title, summary_snapshot: rb.summary,
        severity_snapshot: Runbook.severities[severity],
        authored_by: user, published_at: Time.current
      )
      rb.update!(current_version_id: v.id)
      [rb, user]
    end
  end
end
