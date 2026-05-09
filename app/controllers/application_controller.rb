class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :set_current_user

  private

  def set_current_user
    Current.user = User.find_by(email: "ar@runbook.local") || User.first
  end
end
