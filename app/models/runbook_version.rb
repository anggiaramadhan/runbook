class RunbookVersion < ApplicationRecord
  belongs_to :runbook, inverse_of: :versions
  belongs_to :authored_by, class_name: "User", optional: true
  has_many :runs, dependent: :destroy

  enum :status, {draft: 0, published: 1, archived: 2}, prefix: :status

  validates :number, presence: true, uniqueness: {scope: :runbook_id}

  scope :ordered, -> { order(number: :desc) }

  def label = "v#{number}"
end
