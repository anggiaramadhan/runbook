module Search
  module Actions
    class ParseQuery
      extend LightService::Action

      expects :query
      promises :keywords, :tag_filters, :owner_filters, :severity_filter

      executed do |ctx|
        keywords = []
        tags = []
        owners = []
        sev = nil

        ctx.query.scan(/(?:tag|owner|sev[<=:]+|sev)\s*:\s*\S+|\S+/).each do |tok|
          case tok
          when /\Atag:(.+)\z/i then tags << $1.downcase
          when /\Aowner:(.+)\z/i then owners << $1.downcase
          when /\Asev<=?:(\d)\z/i then sev = $1.to_i
          when /\Asev:(\d)\z/i then sev = $1.to_i
          else keywords << tok
          end
        end

        ctx.keywords = keywords.join(" ").strip
        ctx.tag_filters = tags
        ctx.owner_filters = owners
        ctx.severity_filter = sev
      end
    end
  end
end
