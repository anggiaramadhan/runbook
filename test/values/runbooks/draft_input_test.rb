require "test_helper"

module Runbooks
  class DraftInputTest < ActiveSupport::TestCase
    test "from_params permits the documented attributes" do
      params = ActionController::Parameters.new(
        runbook: {title: "T", summary: "S", severity: "high", body_markdown: "## hi", evil: "ignored"}
      )
      input = DraftInput.from_params(params)

      assert_equal "T", input.title
      assert_equal "S", input.summary
      assert_equal "high", input.severity
      assert_equal "## hi", input.body_markdown
      assert input.includes?(:title)
      assert input.includes?(:body_markdown)
    end

    test "severity_level resolves via Severity value object" do
      assert_equal 1, DraftInput.new(severity: "critical").severity_level
      assert_equal 2, DraftInput.new(severity: :high).severity_level
      assert_nil DraftInput.new({}).severity_level
    end

    test "empty? when no permitted keys present" do
      assert DraftInput.empty.empty?
      refute DraftInput.new(title: "x").empty?
    end
  end
end
