require "test_helper"

class MarkdownRendererTest < ActiveSupport::TestCase
  test "renders headings and code blocks with rouge" do
    md = <<~MD
      ### 01. Drain reads
      Move the connection pool away.

      ```bash:drain.sh
      $ ./scripts/drain.sh --grace 90s
      ```
    MD
    html = MarkdownRenderer.render(md)

    assert_includes html, "Drain reads"
    assert_includes html, "code-block-header"
    assert_includes html, "code-filename"
    assert_includes html, %(class="language-bash")
    assert_includes html, "drain.sh"
  end

  test "parses sections by H2" do
    md = <<~MD
      Intro text.

      ## Prerequisites
      - one
      - two

      ## Procedure
      ### 01. Step
      Do it.
    MD
    sections = MarkdownRenderer.parse_sections(md)

    assert_match(/Intro text/, sections[:intro])
    assert_match(/one/, sections[:prerequisites])
    assert_match(/01\. Step/, sections[:procedure])
  end
end
