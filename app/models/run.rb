class Run < ApplicationRecord
  belongs_to :runbook
  belongs_to :runbook_version
  belongs_to :started_by, class_name: "User", optional: true
  has_many :checklist_items, -> { order(:position) }, dependent: :destroy

  enum :status, {running: 0, completed: 1, aborted: 2}, prefix: :status

  scope :latest, -> { order(started_at: :desc) }

  def progress
    total = checklist_items.count
    return 0 if total.zero?
    completed = checklist_items.where(status: ChecklistItem.statuses[:complete]).count
    (completed * 100.0 / total).round
  end
end
