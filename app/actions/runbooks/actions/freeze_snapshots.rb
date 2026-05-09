module Runbooks
  module Actions
    class FreezeSnapshots
      extend LightService::Action

      expects :draft

      executed do |ctx|
        ctx.draft.snapshot_from!(ctx.draft.runbook)
      end
    end
  end
end
