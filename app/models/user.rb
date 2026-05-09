class User < ApplicationRecord
  belongs_to :team, optional: true

  has_many :stars, dependent: :destroy
  has_many :starred_runbooks, through: :stars, source: :runbook
  has_many :recent_views, dependent: :destroy
  has_many :authored_versions, class_name: "RunbookVersion", foreign_key: :authored_by_id, inverse_of: :authored_by, dependent: :nullify
  has_many :runs, foreign_key: :started_by_id, inverse_of: :started_by, dependent: :nullify

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :initials, presence: true, length: {maximum: 4}

  before_validation :assign_initials

  private

  def assign_initials
    return if initials.present?
    return unless name.present?
    self.initials = name.split(/\s+/).first(2).map { it[0]&.upcase }.join
  end
end
