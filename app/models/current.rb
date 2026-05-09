class Current < ActiveSupport::CurrentAttributes
  attribute :user

  def user
    super || User.find_by(email: "ar@runbook.local")
  end
end
