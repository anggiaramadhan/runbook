require "test_helper"

class RunTest < ActiveSupport::TestCase
  test "progress reports percent of complete items" do
    rb, user = make_runbook
    run = rb.runs.create!(runbook_version: rb.current_version, started_by: user, status: :running, started_at: Time.current)
    run.checklist_items.create!(position: 1, kind: :step, status: :complete, title: "a")
    run.checklist_items.create!(position: 2, kind: :step, status: :pending, title: "b")
    run.checklist_items.create!(position: 3, kind: :step, status: :pending, title: "c")
    run.checklist_items.create!(position: 4, kind: :step, status: :pending, title: "d")
    assert_equal 25, run.progress
  end
end
