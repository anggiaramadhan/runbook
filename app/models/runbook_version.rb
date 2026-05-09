class RunbookVersion < ApplicationRecord
  belongs_to :runbook, inverse_of: :versions
  belongs_to :authored_by, class_name: "User", optional: true
  has_many :runs, dependent: :destroy

  enum :status, {draft: 0, published: 1, archived: 2}, prefix: :status

  validates :number, presence: true, uniqueness: {scope: :runbook_id}

  scope :ordered, -> { order(number: :desc) }

  def label = "v#{number}"

  def parsed_sections
    @parsed_sections ||= MarkdownRenderer.parse_sections(body_markdown.to_s)
  end

  # Items derived from this version's prereq + procedure markdown that should
  # seed a Run's checklist. Returns an array of attribute hashes ready for
  # ChecklistItem.create!.
  def checklist_template
    items = []

    parsed_sections[:prerequisites].to_s.lines.map(&:strip).each do |line|
      next unless line.start_with?("-", "*")
      text = line.sub(/^[-*]\s*\[[ xX]\]\s*/, "").sub(/^[-*]\s*/, "").split("—").first.to_s.strip
      next if text.empty?
      items << {kind: :prereq, status: :pending, title: text}
    end

    parsed_sections[:procedure].to_s.scan(/^###\s+\d+[.\s]+([^\n]+)\n(.*?)(?=^###\s+|\z)/m).each do |title, detail|
      items << {
        kind: :step, status: :pending,
        title: title.strip,
        detail: detail.lines.first(2).join.strip
      }
    end

    items
  end

  # Freeze the runbook's current title/summary/severity into this version and
  # render the markdown body once.
  def snapshot_from!(source_runbook)
    update!(
      title_snapshot: source_runbook.title,
      summary_snapshot: source_runbook.summary,
      severity_snapshot: Runbook.severities[source_runbook.severity],
      body_html: MarkdownRenderer.render(body_markdown.to_s)
    )
  end

  def publish!
    update!(status: :published, published_at: Time.current)
  end
end
