class Task < ApplicationRecord
  STATUSES = {
    new: "new",
    active: "active",
    completed: "completed",
    cancelled: "cancelled",
    archived: "archived"
  }.freeze

  enum :status, STATUSES, prefix: true

  belongs_to :user
  has_one :recurrence_rule, dependent: :destroy
  has_many :task_events, dependent: :restrict_with_error
  has_many :task_tags, dependent: :destroy
  has_many :tags, through: :task_tags

  accepts_nested_attributes_for :recurrence_rule

  validates :title, presence: true
  validates :status, presence: true, inclusion: { in: STATUSES.values }
  validates :scheduled_at, presence: true, unless: :status_new?

  scope :active_for_materialization, -> { status_active.where.not(scheduled_at: nil) }

  def recurring?
    recurrence_rule.present?
  end

  def one_time?
    !recurring?
  end
end
