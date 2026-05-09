class SearchResultPresenter
  MARKER_OPEN = "[[m]]".freeze
  MARKER_CLOSE = "[[/m]]".freeze

  attr_reader :runbook

  def initialize(runbook:, score: nil, snippet: nil)
    @runbook = runbook
    @score = score
    @raw_snippet = snippet
  end

  def match_label
    return nil unless @score
    pct = (100.0 * (1.0 - (@score.abs / 10.0))).clamp(50, 99).round
    "#{pct}% match"
  end

  # Returns html_safe HTML with <mark>…</mark> rendered from the placeholder
  # tokens emitted by the FTS5 snippet() call.
  def snippet_html
    return nil if @raw_snippet.blank?
    escaped = ERB::Util.html_escape(@raw_snippet)
    escaped
      .gsub(MARKER_OPEN, "<mark>")
      .gsub(MARKER_CLOSE, "</mark>")
      .html_safe
  end

  def has_snippet?
    @raw_snippet.present?
  end
end
