module Runs
  module Actions
    class SeedChecklistFromMarkdown
      extend LightService::Action

      expects :run, :version

      executed do |ctx|
        sections = MarkdownRenderer.parse_sections(ctx.version.body_markdown.to_s)
        position = 0

        sections[:prerequisites].to_s.lines.map(&:strip).each do |line|
          next unless line.start_with?("-", "*")
          text = line.sub(/^[-*]\s*\[[ xX]\]\s*/, "").sub(/^[-*]\s*/, "").split("—").first.to_s.strip
          next if text.empty?
          ctx.run.checklist_items.create!(position: (position += 1), kind: :prereq, status: :pending, title: text)
        end

        sections[:procedure].to_s.scan(/^###\s+\d+[.\s]+([^\n]+)\n(.*?)(?=^###\s+|\z)/m).each do |title, detail|
          ctx.run.checklist_items.create!(
            position: (position += 1),
            kind: :step, status: :pending,
            title: title.strip,
            detail: detail.lines.first(2).join.strip
          )
        end
      end
    end
  end
end
