require "commonmarker"
require "rouge"

class MarkdownRenderer
  def self.render(markdown)
    return "" if markdown.blank?

    html = Commonmarker.to_html(
      markdown,
      options: {
        parse: {smart: true},
        render: {unsafe: false, hardbreaks: false}
      },
      plugins: {syntax_highlighter: nil}
    ).to_s

    apply_syntax_highlighting(html)
  end

  def self.apply_syntax_highlighting(html)
    html.gsub(/<pre(?:\s+lang="([^"]*)")?>(?:<code(?:\s+class="language-([^" ]+)( [^"]+)?")?>)?([^<]*)<\/code><\/pre>/m) do
      lang_attr = Regexp.last_match(1)
      lang_class = Regexp.last_match(2)
      filename_blob = Regexp.last_match(3)&.strip
      raw_text = CGI.unescapeHTML(Regexp.last_match(4).to_s)

      # We use the convention `lang:filename` in code fences (commonmarker
      # truncates the info string at whitespace, so `:` is the safe separator).
      pieces = (lang_attr || lang_class).to_s.split(":", 2)
      lang = pieces.first.presence || "text"
      filename = filename_blob.presence || pieces[1]
      raw = raw_text

      lexer = Rouge::Lexer.find(lang) || Rouge::Lexers::PlainText
      formatter = Rouge::Formatters::HTML.new
      highlighted = formatter.format(lexer.lex(raw))

      header = if filename
        %(<div class="code-block-header"><span class="code-lang">#{lang}</span><span class="code-sep">·</span><span class="code-filename">#{filename}</span><button class="code-copy">Copy</button></div>)
      else
        ""
      end

      %(<div class="code-block">#{header}<pre><code class="language-#{lang}">#{highlighted}</code></pre></div>)
    end.html_safe
  end

  def self.parse_sections(markdown)
    sections = {intro: "", prerequisites: nil, environment: nil, escalation: nil, procedure: nil, other: []}
    return sections if markdown.blank?

    current_key = :intro
    current = []
    markdown.each_line do |line|
      if (m = line.match(/^##\s+(.+?)\s*$/))
        flush_section(sections, current_key, current)
        current = []
        current_key = case m[1].downcase
        when /prerequisite/ then :prerequisites
        when /environment/ then :environment
        when /escalation/ then :escalation
        when /procedure/ then :procedure
        else [:other, m[1]]
        end
      else
        current << line
      end
    end
    flush_section(sections, current_key, current)
    sections
  end

  def self.flush_section(sections, key, lines)
    body = lines.join.strip
    return if body.empty? && key != :intro
    if key.is_a?(Array)
      sections[:other] << {title: key[1], body: body}
    else
      sections[key] = body
    end
  end
end
