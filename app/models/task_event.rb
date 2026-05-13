class TaskEvent < ApplicationRecord
  STATUSES = {
    planned: "planned",
    in_progress: "in_progress",
    done: "done",
    missed: "missed",
    cancelled: "cancelled"
  }.freeze

  enum :status, STATUSES, prefix: true

  belongs_to :task
  belongs_to :user

  validates :scheduled_at, :title, :status, presence: true
  validates :status, inclusion: { in: STATUSES.values }
  validate :user_matches_task
  validate :rescheduled_within_same_moscow_day, on: :update

  scope :unfinished, -> { where(status: %w[planned in_progress]) }
  scope :overdue, -> { unfinished.where(scheduled_at: ...Time.current) }

  def moscow_scheduled_date
    scheduled_at.in_time_zone(TaskEvents::Calendar::TIME_ZONE).to_date
  end

  private

  def user_matches_task
    return if task.blank? || user_id == task.user_id

    errors.add(:user_id, "must match task owner")
  end

  def rescheduled_within_same_moscow_day
    return unless will_save_change_to_scheduled_at? && scheduled_at_was.present? && scheduled_at.present?

    previous_date = scheduled_at_was.in_time_zone(TaskEvents::Calendar::TIME_ZONE).to_date
    current_date = scheduled_at.in_time_zone(TaskEvents::Calendar::TIME_ZONE).to_date
    errors.add(:scheduled_at, "can only be moved within the same date") if previous_date != current_date
  end
end
