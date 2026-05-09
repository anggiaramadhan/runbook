class ChecklistItem < ApplicationRecord
  belongs_to :run

  enum :kind, {prereq: 0, step: 1, verify: 2, postflight: 3}, prefix: :kind
  enum :status, {pending: 0, in_progress: 1, complete: 2, skipped: 3}, prefix: :status

  validates :title, presence: true
  validates :position, presence: true

  scope :ordered, -> { order(:position) }
end
