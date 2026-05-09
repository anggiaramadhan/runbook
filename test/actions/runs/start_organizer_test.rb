require "test_helper"

class Runs::StartOrganizerTest < ActiveSupport::TestCase
  test "creates a running run and seeds checklist from prereqs + procedure" do
    body = <<~MD
      ## Prerequisites
      - First check
      - Second check

      ## Procedure
      ### 01. First step
      Do this.

      ### 02. Second step
      Do that.
    MD
    rb, user = make_runbook(body: body)

    result = Runs::StartOrganizer.call(runbook: rb, actor: user)

    assert result.success?, result.message
    run = result.run
    assert run.status_running?
    titles = run.checklist_items.order(:position).pluck(:title)
    assert_equal ["First check", "Second check", "First step", "Second step"], titles
    kinds = run.checklist_items.order(:position).pluck(:kind)
    assert_equal ["prereq", "prereq", "step", "step"], kinds
  end
end
