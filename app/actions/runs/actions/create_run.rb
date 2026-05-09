module Runs
  module Actions
    class CreateRun
      extend LightService::Action

      expects :runbook, :version, :actor
      promises :run

      executed do |ctx|
        ctx.run = ctx.runbook.start_run!(actor: ctx.actor)
      end
    end
  end
end
