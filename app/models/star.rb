class Star < ApplicationRecord
  belongs_to :user
  belongs_to :runbook, counter_cache: :starred_count

  validates :user_id, uniqueness: {scope: :runbook_id}
end
