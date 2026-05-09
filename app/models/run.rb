class Run < ApplicationRecord
  belongs_to :runbook
  belongs_to :runbook_version
  belongs_to :started_by, class_name: "User", optional: true
  has_many :checklist_items, -> { order(:position) }, dependent: :destroy

  enum :status, {running: 0, completed: 1, aborted: 2}, prefix: :status

  scope :latest, -> { order(started_at: :desc) }

  def progress
    total = checklist_items.size
    return 0 if total.zero?
    (checklist_items.count(&:status_complete?) * 100.0 / total).round
  end
end
