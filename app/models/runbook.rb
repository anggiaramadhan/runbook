class Runbook < ApplicationRecord
  SEVERITIES = {critical: 1, high: 2, routine: 3}.freeze

  belongs_to :owner_team, class_name: "Team", optional: true
  belongs_to :current_version, class_name: "RunbookVersion", optional: true

  has_many :versions, class_name: "RunbookVersion", dependent: :destroy, inverse_of: :runbook
  has_many :runbook_tags, dependent: :destroy
  has_many :tags, through: :runbook_tags
  has_many :runs, dependent: :destroy
  has_many :stars, dependent: :destroy
  has_many :recent_views, dependent: :destroy

  enum :severity, SEVERITIES, prefix: :severity

  validates :slug, presence: true, uniqueness: true
  validates :title, presence: true
  validates :severity, presence: true

  before_validation :assign_slug

  scope :alphabetical, -> { order(:title) }
  scope :recently_updated, -> { order(updated_at: :desc) }
  scope :most_run, -> { order(runs_count: :desc, updated_at: :desc) }
  scope :starred_first, -> { order(starred_count: :desc, updated_at: :desc) }
  scope :with_severity, ->(sev) { where(severity: sev) if sev.present? }
  scope :with_tag, ->(tag_id) {
    if tag_id.present?
      joins(:runbook_tags).where(runbook_tags: {tag_id: tag_id}).distinct
    end
  }
  scope :owned_by, ->(team_id) { where(owner_team_id: team_id) if team_id.present? }

  def to_param = slug

  def latest_draft
    versions.where(status: RunbookVersion.statuses[:draft]).order(number: :desc).first
  end

  def latest_published
    versions.where(status: RunbookVersion.statuses[:published]).order(number: :desc).first
  end

  def published_or_first_version
    current_version || latest_published || versions.order(number: :asc).first
  end

  def severity_object
    Severity.from(severity.to_sym)
  end

  # Snapshots the current published version, creates a new running Run, seeds
  # the checklist from the version's template, and bumps runs_count.
  def start_run!(actor:)
    transaction do
      version = published_or_first_version
      raise ActiveRecord::RecordInvalid, "Runbook has no published version" unless version

      run = runs.create!(
        runbook_version: version,
        started_by: actor,
        status: :running,
        started_at: Time.current
      )
      version.checklist_template.each.with_index(1) do |item, position|
        run.checklist_items.create!(item.merge(position: position))
      end
      increment!(:runs_count)
      run
    end
  end

  # Mark a draft version as published, point the runbook at it, and reindex.
  def promote!(version)
    transaction do
      version.publish!
      update!(current_version_id: version.id, updated_at: Time.current)
    end
    RunbookSearchIndex.upsert(self, version: version)
    self
  end

  def severity_label
    severity_object.label
  end

  private

  def assign_slug
    self.slug ||= title&.parameterize
  end
end
