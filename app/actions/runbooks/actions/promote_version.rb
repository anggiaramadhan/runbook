module Runbooks
  module Actions
    class PromoteVersion
      extend LightService::Action

      expects :draft, :runbook

      executed do |ctx|
        ctx.draft.update!(status: :published, published_at: Time.current)
        ctx.runbook.update!(current_version_id: ctx.draft.id, updated_at: Time.current)
      end
    end
  end
end
