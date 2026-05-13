# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_13_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "recurrence_rules", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "dates", default: [], null: false, array: true
    t.integer "day_of_month"
    t.date "ends_on"
    t.integer "interval", default: 1, null: false
    t.string "kind", null: false
    t.string "parity"
    t.date "starts_on"
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["task_id"], name: "index_recurrence_rules_on_task_id", unique: true
    t.check_constraint "\"interval\" > 0", name: "recurrence_rules_interval_check"
    t.check_constraint "day_of_month IS NULL OR day_of_month >= 1 AND day_of_month <= 31", name: "recurrence_rules_day_of_month_check"
    t.check_constraint "kind::text = ANY (ARRAY['daily'::character varying, 'monthly_day'::character varying, 'specific_dates'::character varying, 'month_day_parity'::character varying]::text[])", name: "recurrence_rules_kind_check"
    t.check_constraint "parity IS NULL OR (parity::text = ANY (ARRAY['even'::character varying, 'odd'::character varying]::text[]))", name: "recurrence_rules_parity_check"
  end

  create_table "tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.boolean "protected", default: false, null: false
    t.datetime "updated_at", null: false
    t.index "lower(btrim((name)::text))", name: "index_tags_on_normalized_name", unique: true
  end

  create_table "task_events", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "scheduled_at", null: false
    t.string "status", default: "planned", null: false
    t.bigint "task_id", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index "task_id, date(((scheduled_at AT TIME ZONE 'UTC'::text) AT TIME ZONE 'Europe/Moscow'::text))", name: "index_task_events_on_task_id_and_moscow_scheduled_date", unique: true
    t.index ["task_id"], name: "index_task_events_on_task_id"
    t.index ["user_id", "scheduled_at"], name: "index_task_events_on_user_id_and_scheduled_at"
    t.index ["user_id", "status", "scheduled_at"], name: "index_task_events_on_user_id_and_status_and_scheduled_at"
    t.index ["user_id"], name: "index_task_events_on_user_id"
    t.check_constraint "status::text = ANY (ARRAY['planned'::character varying, 'in_progress'::character varying, 'done'::character varying, 'missed'::character varying, 'cancelled'::character varying]::text[])", name: "task_events_status_check"
  end

  create_table "task_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "tag_id", null: false
    t.bigint "task_id", null: false
    t.datetime "updated_at", null: false
    t.index ["tag_id"], name: "index_task_tags_on_tag_id"
    t.index ["task_id", "tag_id"], name: "index_task_tags_on_task_id_and_tag_id", unique: true
    t.index ["task_id"], name: "index_task_tags_on_task_id"
  end

  create_table "tasks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.text "description"
    t.datetime "scheduled_at"
    t.string "status", default: "new", null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["scheduled_at"], name: "index_tasks_on_scheduled_at"
    t.index ["status"], name: "index_tasks_on_status"
    t.index ["user_id", "status", "scheduled_at"], name: "index_tasks_on_user_id_and_status_and_scheduled_at"
    t.index ["user_id"], name: "index_tasks_on_user_id"
    t.check_constraint "status::text = ANY (ARRAY['new'::character varying, 'active'::character varying, 'completed'::character varying, 'cancelled'::character varying, 'archived'::character varying]::text[])", name: "tasks_status_check"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "role", default: "user", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.check_constraint "role::text = ANY (ARRAY['user'::character varying, 'supervisor'::character varying, 'admin'::character varying]::text[])", name: "users_role_check"
  end

  add_foreign_key "recurrence_rules", "tasks"
  add_foreign_key "task_events", "tasks"
  add_foreign_key "task_events", "users"
  add_foreign_key "task_tags", "tags"
  add_foreign_key "task_tags", "tasks"
  add_foreign_key "tasks", "users"
end
