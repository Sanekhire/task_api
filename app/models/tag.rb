class Tag < ApplicationRecord
  PROTECTED_NAMES = %w[отчетность операции звонок].freeze

  has_many :task_tags, dependent: :restrict_with_error
  has_many :tasks, through: :task_tags

  normalizes :name, with: ->(name) { name.strip.downcase }

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  before_validation :mark_protected_name
  validate :protected_tag_is_immutable, on: :update

  private

  def mark_protected_name
    self.protected = true if PROTECTED_NAMES.include?(name)
  end

  def protected_tag_is_immutable
    return unless protected_was

    errors.add(:base, "protected tags cannot be changed") if name_changed? || protected_changed?
  end
end
