require "test_helper"

class RunbookTest < ActiveSupport::TestCase
  test "auto-generates slug from title" do
    rb = Runbook.create!(title: "Restart the world", severity: :routine)
    assert_equal "restart-the-world", rb.slug
  end

  test "severity_label maps to S1/S2/S3" do
    rb, _ = make_runbook(severity: :critical)
    assert_equal "S1", rb.severity_label
  end

  test "with_severity / with_tag scopes" do
    rb1, _ = make_runbook(severity: :critical)
    rb2, _ = make_runbook(severity: :high)
    tag = Tag.create!(name: "redis-#{SecureRandom.hex(2)}")
    rb1.tags << tag

    assert_equal [rb1.id], Runbook.with_severity(1).pluck(:id).sort & [rb1.id, rb2.id]
    assert_equal [rb1.id], Runbook.with_tag(tag.id).pluck(:id)
  end
end
