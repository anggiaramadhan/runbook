module Runs
  module Actions
    class StartStep
      extend LightService::Action

      expects :item

      executed do |ctx|
        ctx.item.update!(status: :in_progress, started_at: Time.current)
      end
    end
  end
end
