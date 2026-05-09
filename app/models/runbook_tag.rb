class RunbookTag < ApplicationRecord
  belongs_to :runbook
  belongs_to :tag, counter_cache: :runbooks_count
end
