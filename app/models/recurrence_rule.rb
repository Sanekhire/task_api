class RecurrenceRule < ApplicationRecord
  KINDS = {
    daily: "daily",
    monthly_day: "monthly_day",
    specific_dates: "specific_dates",
    month_day_parity: "month_day_parity"
  }.freeze

  PARITIES = {
    even: "even",
    odd: "odd"
  }.freeze

  enum :kind, KINDS, prefix: true
  enum :parity, PARITIES, prefix: true, allow_nil: true

  belongs_to :task

  validates :kind, presence: true, inclusion: { in: KINDS.values }
  validates :interval, numericality: { only_integer: true, greater_than: 0 }
  validates :day_of_month,
            numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 31 },
            allow_nil: true
  validates :parity, inclusion: { in: PARITIES.values }, allow_nil: true
  validate :required_options_for_kind

  private

  def required_options_for_kind
    errors.add(:day_of_month, "is required") if kind_monthly_day? && day_of_month.blank?
    errors.add(:dates, "must include at least one date") if kind_specific_dates? && dates.blank?
    errors.add(:parity, "is required") if kind_month_day_parity? && parity.blank?
  end
end
