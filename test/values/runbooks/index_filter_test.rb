require "test_helper"

module Runbooks
  class IndexFilterTest < ActiveSupport::TestCase
    def fake_params(hash)
      ActionController::Parameters.new(hash)
    end

    test "default sort is recent and view is rows" do
      filter = IndexFilter.new(fake_params({}))
      assert_equal "recent", filter.sort_key
      assert_equal "Recently updated", filter.sort_label
      assert_equal :rows, filter.view_mode
    end

    test "applied_chips include severity and tag with remove params that drop them" do
      _, _ = make_runbook
      tag = Tag.create!(name: "demo-#{SecureRandom.hex(2)}")

      params = fake_params(severity: "1", tag: tag.slug, sort: "alpha")
      filter = IndexFilter.new(params)

      chips = filter.applied_chips
      assert_equal ["severity", "tag"], chips.map(&:prefix)

      sev_remove = chips.first.remove_params
      assert_not sev_remove.key?(:severity), sev_remove.inspect
      assert_equal tag.slug, sev_remove["tag"]
      assert_equal true, sev_remove[:only_path]
    end

    test "scope chains severity and tag" do
      rb1, _ = make_runbook(severity: :critical)
      rb2, _ = make_runbook(severity: :high)
      tag = Tag.create!(name: "shared-#{SecureRandom.hex(2)}")
      rb1.tags << tag

      ids = IndexFilter.new(fake_params(severity: "1", tag: tag.slug)).scope.pluck(:id)
      assert_equal [rb1.id], ids
      refute_includes ids, rb2.id
    end
  end
end
