class Team < ApplicationRecord
  has_many :users, dependent: :nullify
  has_many :runbooks, foreign_key: :owner_team_id, dependent: :nullify, inverse_of: :owner_team

  validates :name, presence: true
  validates :slug, presence: true, uniqueness: true

  before_validation :assign_slug

  private

  def assign_slug
    self.slug ||= name&.parameterize
  end
end
