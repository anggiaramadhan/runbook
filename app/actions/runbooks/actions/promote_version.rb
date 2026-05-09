module Runbooks
  module Actions
    class PromoteVersion
      extend LightService::Action

      expects :draft, :runbook

      executed do |ctx|
        ctx.runbook.promote!(ctx.draft)
      end
    end
  end
end
