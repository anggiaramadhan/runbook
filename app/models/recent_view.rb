class RecentView < ApplicationRecord
  belongs_to :user
  belongs_to :runbook
end
