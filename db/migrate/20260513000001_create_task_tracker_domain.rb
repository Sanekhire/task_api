class CreateTaskTrackerDomain < ActiveRecord::Migration[8.1]
  MOSCOW_DATE_EXPRESSION = "DATE(scheduled_at AT TIME ZONE 'UTC' AT TIME ZONE 'Europe/Moscow')".freeze

  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :role, null: false, default: "user"

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_check_constraint :users,
                         "role IN ('user', 'supervisor', 'admin')",
                         name: "users_role_check"

    create_table :tasks do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.text :description
      t.datetime :scheduled_at
      t.string :status, null: false, default: "new"

      t.timestamps
    end

    add_index :tasks, :status
    add_index :tasks, :scheduled_at
    add_index :tasks, %i[user_id status scheduled_at]
    add_check_constraint :tasks,
                         "status IN ('new', 'active', 'completed', 'cancelled', 'archived')",
                         name: "tasks_status_check"

    create_table :recurrence_rules do |t|
      t.references :task, null: false, foreign_key: true, index: { unique: true }
      t.string :kind, null: false
      t.integer :interval, null: false, default: 1
      t.integer :day_of_month
      t.date :dates, array: true, null: false, default: []
      t.string :parity
      t.date :starts_on
      t.date :ends_on

      t.timestamps
    end

    add_check_constraint :recurrence_rules,
                         "kind IN ('daily', 'monthly_day', 'specific_dates', 'month_day_parity')",
                         name: "recurrence_rules_kind_check"
    add_check_constraint :recurrence_rules,
                         "interval > 0",
                         name: "recurrence_rules_interval_check"
    add_check_constraint :recurrence_rules,
                         "day_of_month IS NULL OR day_of_month BETWEEN 1 AND 31",
                         name: "recurrence_rules_day_of_month_check"
    add_check_constraint :recurrence_rules,
                         "parity IS NULL OR parity IN ('even', 'odd')",
                         name: "recurrence_rules_parity_check"

    create_table :task_events do |t|
      t.references :task, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.datetime :scheduled_at, null: false
      t.string :title, null: false
      t.text :description
      t.string :status, null: false, default: "planned"

      t.timestamps
    end

    add_index :task_events, %i[user_id scheduled_at]
    add_index :task_events, %i[user_id status scheduled_at]
    add_index :task_events,
              "task_id, (#{MOSCOW_DATE_EXPRESSION})",
              unique: true,
              name: "index_task_events_on_task_id_and_moscow_scheduled_date"
    add_check_constraint :task_events,
                         "status IN ('planned', 'in_progress', 'done', 'missed', 'cancelled')",
                         name: "task_events_status_check"

    create_table :tags do |t|
      t.string :name, null: false
      t.boolean :protected, null: false, default: false

      t.timestamps
    end

    add_index :tags, "LOWER(BTRIM(name))", unique: true, name: "index_tags_on_normalized_name"

    create_table :task_tags do |t|
      t.references :task, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true

      t.timestamps
    end

    add_index :task_tags, %i[task_id tag_id], unique: true
  end
end
