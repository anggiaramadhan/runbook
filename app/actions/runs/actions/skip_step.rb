module Runs
  module Actions
    class SkipStep
      extend LightService::Action

      expects :item
      expects :note, default: nil

      executed do |ctx|
        ctx.item.update!(status: :skipped, completed_at: Time.current, note: ctx.note)
      end
    end
  end
end
