class RunbookVersionPresenter
  PrereqItem = Data.define(:checked, :text, :hint, :explicit)
  EnvironmentRow = Data.define(:key, :value)
  EscalationStep = Data.define(:position, :name, :detail)
  ProcedureStep = Data.define(:number, :title, :html)
  OtherSection = Data.define(:title, :html)

  attr_reader :version

  def initialize(version)
    @version = version
  end

  def sections
    @sections ||= MarkdownRenderer.parse_sections(version.body_markdown.to_s)
  end

  def intro_html
    return nil unless sections[:intro].present?
    safe_render(sections[:intro])
  end

  def prerequisites_items
    @prerequisites_items ||= parse_check_items(sections[:prerequisites])
  end

  def has_prerequisites? = sections[:prerequisites].present?

  def environment_rows
    @environment_rows ||= parse_kv_list(sections[:environment])
  end

  def has_environment? = sections[:environment].present?

  def escalation_steps
    @escalation_steps ||= parse_escalation(sections[:escalation])
  end

  def has_escalation? = sections[:escalation].present?

  def procedure_intro_html
    return nil unless has_procedure?
    intro = sections[:procedure].split(/^###\s+/, 2).first.to_s.strip
    intro.empty? ? nil : safe_render(intro)
  end

  def procedure_steps
    return [] unless has_procedure?
    sections[:procedure].scan(/^###\s+(\d+)[.\s]+([^\n]+)\n(.*?)(?=^###\s+|\z)/m).map do |num, title, content|
      ProcedureStep.new(number: num, title: title.strip, html: safe_render(content))
    end
  end

  def has_procedure? = sections[:procedure].present?

  def other_sections
    sections[:other].map do |s|
      OtherSection.new(title: s[:title], html: safe_render(s[:body]))
    end
  end

  def body_html
    safe_render(version.body_markdown.to_s)
  end

  private

  def safe_render(markdown)
    MarkdownRenderer.render(markdown)
  end

  def parse_check_items(markdown)
    items = []
    markdown.to_s.lines.each do |line|
      line = line.strip
      next if line.empty?
      if (m = line.match(/^[-*]\s*\[([ xX])\]\s*(.+)$/))
        text = m[2]
        hint = nil
        if text.include?("—")
          parts = text.split("—", 2)
          text = parts[0].strip
          hint = parts[1].strip
        end
        items << PrereqItem.new(checked: m[1].downcase == "x", text: text, hint: hint, explicit: true)
      elsif (m = line.match(/^[-*]\s*(.+)$/))
        items << PrereqItem.new(checked: true, text: m[1].strip, hint: nil, explicit: false)
      end
    end
    items
  end

  def parse_kv_list(markdown)
    rows = []
    markdown.to_s.lines.each do |line|
      line = line.strip.sub(/^[-*]\s*/, "")
      if (m = line.match(/^\*\*([^*]+):\*\*\s*(.+)$/))
        rows << EnvironmentRow.new(key: m[1].strip, value: m[2].strip)
      elsif (m = line.match(/^\*\*([^*]+)\*\*\s*[:-]?\s*(.+)$/))
        rows << EnvironmentRow.new(key: m[1].strip.delete_suffix(":"), value: m[2].strip)
      end
    end
    rows
  end

  def parse_escalation(markdown)
    items = markdown.to_s.lines.map(&:strip).reject(&:empty?)
    items.each_with_index.map do |line, idx|
      line = line.sub(/^[-*]\s*/, "")
      name, detail = line.split("—", 2).map { it&.strip }
      EscalationStep.new(position: idx + 1, name: name, detail: detail)
    end
  end
end
