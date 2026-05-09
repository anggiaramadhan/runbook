class Tag < ApplicationRecord
  has_many :runbook_tags, dependent: :destroy
  has_many :runbooks, through: :runbook_tags

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :assign_slug

  scope :popular, -> { order(runbooks_count: :desc, name: :asc) }
  scope :by_name, -> { order(:name) }

  def to_param = slug

  private

  def assign_slug
    self.slug ||= name&.parameterize
  end
end
