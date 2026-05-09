module Runbooks
  module Actions
    class LoadDraftForPublish
      extend LightService::Action

      expects :runbook
      promises :draft

      executed do |ctx|
        ctx.draft = ctx.runbook.latest_draft
        ctx.fail_and_return!("No draft to publish") unless ctx.draft
      end
    end
  end
end
