require "test_helper"

class RunbookVersionPresenterTest < ActiveSupport::TestCase
  def make_version(body)
    rb, _ = make_runbook(body: body)
    rb.current_version
  end

  test "splits body into typed sections" do
    body = <<~MD
      Promote the standby.

      ## Prerequisites
      - Ready first
      - [ ] Drained second — run drain.sh

      ## Environment
      - **Cluster:** pg-prod
      - **Region:** us-east-1

      ## Escalation
      - @oncall — PagerDuty within 5 min

      ## Procedure
      Phase intro.

      ### 01. First step
      Do this.
    MD
    presenter = RunbookVersionPresenter.new(make_version(body))

    assert presenter.has_prerequisites?
    assert_equal 2, presenter.prerequisites_items.size
    assert_equal "Drained second", presenter.prerequisites_items.last.text
    assert_equal "run drain.sh", presenter.prerequisites_items.last.hint
    refute presenter.prerequisites_items.last.checked

    assert_equal "Cluster", presenter.environment_rows.first.key
    assert_equal "pg-prod", presenter.environment_rows.first.value

    assert_equal 1, presenter.escalation_steps.size
    assert_equal "@oncall", presenter.escalation_steps.first.name

    assert_includes presenter.procedure_intro_html, "Phase intro"
    assert_equal 1, presenter.procedure_steps.size
    assert_equal "01", presenter.procedure_steps.first.number
    assert_equal "First step", presenter.procedure_steps.first.title
  end
end
