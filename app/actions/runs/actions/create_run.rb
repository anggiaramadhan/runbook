module Runs
  module Actions
    class CreateRun
      extend LightService::Action

      expects :runbook, :version, :actor
      promises :run

      executed do |ctx|
        ctx.run = Run.create!(
          runbook: ctx.runbook,
          runbook_version: ctx.version,
          started_by: ctx.actor,
          status: :running,
          started_at: Time.current
        )
        ctx.runbook.increment!(:runs_count)
      end
    end
  end
end
