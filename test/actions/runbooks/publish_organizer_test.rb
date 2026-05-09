require "test_helper"

class Runbooks::PublishOrganizerTest < ActiveSupport::TestCase
  test "promotes the latest draft to published, bumps current_version" do
    rb, user = make_runbook
    draft = rb.versions.create!(
      number: 2, status: :draft, body_markdown: "## Procedure\n### 01. Step\nDo it.",
      title_snapshot: rb.title, summary_snapshot: rb.summary,
      severity_snapshot: Runbook.severities[rb.severity], authored_by: user
    )

    result = Runbooks::PublishOrganizer.call(runbook: rb, actor: user)

    assert result.success?, result.message
    assert_equal "published", draft.reload.status
    assert_equal draft.id, rb.reload.current_version_id
  end

  test "fails when there is no draft" do
    rb, user = make_runbook
    result = Runbooks::PublishOrganizer.call(runbook: rb, actor: user)
    refute result.success?
  end
end
