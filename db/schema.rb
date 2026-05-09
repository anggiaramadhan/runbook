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

ActiveRecord::Schema[8.1].define(version: 2026_05_09_000002) do
  create_table "checklist_items", force: :cascade do |t|
    t.string "command"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.text "detail"
    t.string "estimate"
    t.integer "kind", default: 1, null: false
    t.text "note"
    t.integer "position", null: false
    t.integer "run_id", null: false
    t.datetime "started_at"
    t.integer "status", default: 0, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["run_id", "position"], name: "index_checklist_items_on_run_id_and_position"
    t.index ["run_id"], name: "index_checklist_items_on_run_id"
  end

  create_table "recent_views", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "runbook_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.datetime "viewed_at", null: false
    t.index ["runbook_id"], name: "index_recent_views_on_runbook_id"
    t.index ["user_id", "runbook_id"], name: "index_recent_views_on_user_id_and_runbook_id", unique: true
    t.index ["user_id"], name: "index_recent_views_on_user_id"
    t.index ["viewed_at"], name: "index_recent_views_on_viewed_at"
  end

  create_table "runbook_tags", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "runbook_id", null: false
    t.integer "tag_id", null: false
    t.datetime "updated_at", null: false
    t.index ["runbook_id", "tag_id"], name: "index_runbook_tags_on_runbook_id_and_tag_id", unique: true
    t.index ["runbook_id"], name: "index_runbook_tags_on_runbook_id"
    t.index ["tag_id"], name: "index_runbook_tags_on_tag_id"
  end

  create_table "runbook_versions", force: :cascade do |t|
    t.integer "authored_by_id"
    t.datetime "autosaved_at"
    t.text "body_html"
    t.text "body_markdown"
    t.datetime "created_at", null: false
    t.integer "number", null: false
    t.datetime "published_at"
    t.integer "runbook_id", null: false
    t.integer "severity_snapshot"
    t.integer "status", default: 0, null: false
    t.text "summary_snapshot"
    t.string "title_snapshot"
    t.datetime "updated_at", null: false
    t.index ["authored_by_id"], name: "index_runbook_versions_on_authored_by_id"
    t.index ["runbook_id", "number"], name: "index_runbook_versions_on_runbook_id_and_number", unique: true
    t.index ["runbook_id", "status"], name: "index_runbook_versions_on_runbook_id_and_status"
    t.index ["runbook_id"], name: "index_runbook_versions_on_runbook_id"
  end

  create_table "runbooks", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "current_version_id"
    t.integer "owner_team_id"
    t.integer "runs_count", default: 0, null: false
    t.integer "severity", default: 3, null: false
    t.string "slug", null: false
    t.integer "starred_count", default: 0, null: false
    t.text "summary"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["current_version_id"], name: "index_runbooks_on_current_version_id"
    t.index ["owner_team_id"], name: "index_runbooks_on_owner_team_id"
    t.index ["severity"], name: "index_runbooks_on_severity"
    t.index ["slug"], name: "index_runbooks_on_slug", unique: true
  end

  create_table "runs", force: :cascade do |t|
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.integer "runbook_id", null: false
    t.integer "runbook_version_id", null: false
    t.datetime "started_at"
    t.integer "started_by_id"
    t.integer "status", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["runbook_id"], name: "index_runs_on_runbook_id"
    t.index ["runbook_version_id"], name: "index_runs_on_runbook_version_id"
    t.index ["started_by_id"], name: "index_runs_on_started_by_id"
  end

  create_table "stars", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "runbook_id", null: false
    t.datetime "updated_at", null: false
    t.integer "user_id", null: false
    t.index ["runbook_id"], name: "index_stars_on_runbook_id"
    t.index ["user_id", "runbook_id"], name: "index_stars_on_user_id_and_runbook_id", unique: true
    t.index ["user_id"], name: "index_stars_on_user_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "color"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.integer "runbooks_count", default: 0, null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_tags_on_slug", unique: true
  end

  create_table "teams", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "slug", null: false
    t.datetime "updated_at", null: false
    t.index ["slug"], name: "index_teams_on_slug", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "initials", limit: 4, null: false
    t.string "name", null: false
    t.integer "team_id"
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["team_id"], name: "index_users_on_team_id"
  end

  add_foreign_key "checklist_items", "runs"
  add_foreign_key "recent_views", "runbooks"
  add_foreign_key "recent_views", "users"
  add_foreign_key "runbook_tags", "runbooks"
  add_foreign_key "runbook_tags", "tags"
  add_foreign_key "runbook_versions", "runbooks"
  add_foreign_key "runbook_versions", "users", column: "authored_by_id"
  add_foreign_key "runbooks", "runbook_versions", column: "current_version_id"
  add_foreign_key "runbooks", "teams", column: "owner_team_id"
  add_foreign_key "runs", "runbook_versions"
  add_foreign_key "runs", "runbooks"
  add_foreign_key "runs", "users", column: "started_by_id"
  add_foreign_key "stars", "runbooks"
  add_foreign_key "stars", "users"
  add_foreign_key "users", "teams"

  # Virtual tables defined in this database.
  # Note that virtual tables may not work with other database engines. Be careful if changing database.
end
