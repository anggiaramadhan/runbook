module Runbooks
  module Actions
    class ValidatePublishable
      extend LightService::Action

      expects :draft

      executed do |ctx|
        errors = []
        errors << "Title is blank" if ctx.draft.runbook.title.blank?
        errors << "Body is blank" if ctx.draft.body_markdown.to_s.strip.empty?
        errors << "Severity missing" if ctx.draft.runbook.severity.blank?

        ctx.fail_and_return!(errors.join(", ")) if errors.any?
      end
    end
  end
end
