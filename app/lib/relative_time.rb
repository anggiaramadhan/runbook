class RelativeTime
  def self.format(time, now: Time.current)
    return "—" if time.nil?
    delta = (now - time).to_f
    delta = 0 if delta.negative?

    case delta
    when 0..59 then "#{delta.round}s ago"
    when 60..3599 then "#{(delta / 60).round}m ago"
    when 3600..86_399 then "#{(delta / 3600).round}h ago"
    when 86_400..172_799 then "Yesterday"
    when 172_800..604_799 then "#{(delta / 86_400).round}d ago"
    when 604_800..1_209_599 then "Last week"
    else "#{(delta / 604_800).round}w ago"
    end
  end
end
