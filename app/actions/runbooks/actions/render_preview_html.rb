module Runbooks
  module Actions
    class RenderPreviewHtml
      extend LightService::Action

      expects :draft
      promises :preview_html

      executed do |ctx|
        ctx.preview_html = MarkdownRenderer.render(ctx.draft.body_markdown.to_s)
      end
    end
  end
end
