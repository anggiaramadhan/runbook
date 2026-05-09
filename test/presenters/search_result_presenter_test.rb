require "test_helper"

class SearchResultPresenterTest < ActiveSupport::TestCase
  test "match_label returns a clamped percent" do
    rb, _ = make_runbook
    assert_equal "82% match", SearchResultPresenter.new(runbook: rb, score: -1.8).match_label
    assert_nil SearchResultPresenter.new(runbook: rb, score: nil).match_label
  end

  test "snippet_html escapes content but preserves <mark> markers" do
    rb, _ = make_runbook
    raw = "[[m]]postgres[[/m]] lag <script>"
    presenter = SearchResultPresenter.new(runbook: rb, snippet: raw)

    html = presenter.snippet_html
    assert_includes html, "<mark>postgres</mark>"
    assert_includes html, "&lt;script&gt;"
  end
end
