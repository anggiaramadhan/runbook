module Search
  module Actions
    class QueryFts
      extend LightService::Action

      expects :keywords, :tag_filters, :owner_filters, :severity_filter, :tag, :owner, :severity
      promises :results

      executed do |ctx|
        scope = Runbook.includes(:owner_team, :tags, current_version: :authored_by)

        scope = scope.with_severity(ctx.severity || ctx.severity_filter)
        scope = scope.with_tag(Tag.find_by(slug: ctx.tag)&.id) if ctx.tag.present?
        scope = scope.owned_by(Team.find_by(slug: ctx.owner)&.id) if ctx.owner.present?

        ctx.tag_filters.each do |t|
          tag = Tag.find_by("LOWER(name) = ?", t)
          scope = scope.where(id: tag.runbooks.pluck(:id)) if tag
        end

        ctx.owner_filters.each do |o|
          team = Team.where("LOWER(name) LIKE ?", "%#{o}%").first
          scope = scope.where(owner_team_id: team.id) if team
        end

        if ctx.keywords.present?
          fts_query = ctx.keywords.split(/\s+/).map { |w| %("#{w.gsub('"', '""')}"*) }.join(" AND ")
          ids_with_score = ActiveRecord::Base.connection.exec_query(
            ActiveRecord::Base.sanitize_sql_array([
              "SELECT runbook_id, bm25(runbook_search) AS score, snippet(runbook_search, 3, '<mark>', '</mark>', '…', 16) AS snippet FROM runbook_search WHERE runbook_search MATCH ? ORDER BY score",
              fts_query
            ])
          ).rows
          score_map = ids_with_score.to_h { |row| [row[0].to_i, {score: row[1], snippet: row[2]}] }
          scope = scope.where(id: score_map.keys)
          ranked = scope.to_a.sort_by { |r| score_map[r.id]&.dig(:score) || 999 }
          ctx.results = ranked.map { |r| {runbook: r, score: score_map[r.id][:score], snippet: score_map[r.id][:snippet], match: snippet_match(r, score_map[r.id][:score])} }
        else
          ctx.results = scope.recently_updated.to_a.map { |r| {runbook: r, score: nil, snippet: nil, match: nil} }
        end
      end

      def self.snippet_match(_runbook, score)
        return nil unless score
        # bm25 returns negative; map to a 0-100 percent for display
        pct = (100.0 * (1.0 - (score.abs / 10.0))).clamp(50, 99).round
        "#{pct}% match"
      end
    end
  end
end
