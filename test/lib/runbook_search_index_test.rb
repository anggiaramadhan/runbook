require "test_helper"

class RunbookSearchIndexTest < ActiveSupport::TestCase
  test "upsert inserts a row and replaces existing" do
    rb, _ = make_runbook
    rb.tags << Tag.create!(name: "demo-#{SecureRandom.hex(2)}")

    RunbookSearchIndex.upsert(rb)
    rows = ActiveRecord::Base.connection.execute(
      "SELECT runbook_id, title FROM runbook_search WHERE runbook_id = #{rb.id}"
    ).to_a
    assert_equal 1, rows.size
    assert_equal rb.title, rows.first["title"]

    rb.update!(title: "Updated title")
    RunbookSearchIndex.upsert(rb)
    rows = ActiveRecord::Base.connection.execute(
      "SELECT runbook_id, title FROM runbook_search WHERE runbook_id = #{rb.id}"
    ).to_a
    assert_equal 1, rows.size
    assert_equal "Updated title", rows.first["title"]
  end

  test "delete removes the row" do
    rb, _ = make_runbook
    RunbookSearchIndex.upsert(rb)
    RunbookSearchIndex.delete(rb.id)
    rows = ActiveRecord::Base.connection.execute(
      "SELECT runbook_id FROM runbook_search WHERE runbook_id = #{rb.id}"
    ).to_a
    assert_empty rows
  end
end
