module Runs
  module Actions
    class LoadPublishedVersion
      extend LightService::Action

      expects :runbook
      promises :version

      executed do |ctx|
        ctx.version = ctx.runbook.published_or_first_version
        ctx.fail_and_return!("Runbook has no published version") unless ctx.version
      end
    end
  end
end
