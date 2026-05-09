module Runs
  module Actions
    class CompleteStep
      extend LightService::Action

      expects :item

      executed do |ctx|
        ctx.item.update!(status: :complete, completed_at: Time.current)
      end
    end
  end
end
