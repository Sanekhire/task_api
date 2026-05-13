class User < ApplicationRecord
  ROLES = {
    user: "user",
    supervisor: "supervisor",
    admin: "admin"
  }.freeze

  enum :role, ROLES, prefix: true

  has_many :tasks, dependent: :restrict_with_error
  has_many :task_events, dependent: :restrict_with_error

  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :role, presence: true, inclusion: { in: ROLES.values }
end
