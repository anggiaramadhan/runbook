class CreateRunbookSchema < ActiveRecord::Migration[8.1]
  def change
    create_table :teams do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.timestamps
    end
    add_index :teams, :slug, unique: true

    create_table :users do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.string :initials, null: false, limit: 4
      t.references :team, foreign_key: true
      t.timestamps
    end
    add_index :users, :email, unique: true

    create_table :runbooks do |t|
      t.string :slug, null: false
      t.string :title, null: false
      t.text :summary
      t.integer :severity, null: false, default: 3
      t.references :owner_team, foreign_key: {to_table: :teams}
      t.bigint :current_version_id
      t.integer :runs_count, null: false, default: 0
      t.integer :starred_count, null: false, default: 0
      t.timestamps
    end
    add_index :runbooks, :slug, unique: true
    add_index :runbooks, :severity
    add_index :runbooks, :current_version_id

    create_table :runbook_versions do |t|
      t.references :runbook, null: false, foreign_key: true
      t.integer :number, null: false
      t.integer :status, null: false, default: 0
      t.text :body_markdown
      t.text :body_html
      t.string :title_snapshot
      t.text :summary_snapshot
      t.integer :severity_snapshot
      t.references :authored_by, foreign_key: {to_table: :users}
      t.datetime :published_at
      t.datetime :autosaved_at
      t.timestamps
    end
    add_index :runbook_versions, [:runbook_id, :number], unique: true
    add_index :runbook_versions, [:runbook_id, :status]

    add_foreign_key :runbooks, :runbook_versions, column: :current_version_id

    create_table :tags do |t|
      t.string :name, null: false
      t.string :slug, null: false
      t.string :color
      t.integer :runbooks_count, null: false, default: 0
      t.timestamps
    end
    add_index :tags, :slug, unique: true

    create_table :runbook_tags do |t|
      t.references :runbook, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true
      t.timestamps
    end
    add_index :runbook_tags, [:runbook_id, :tag_id], unique: true

    create_table :runs do |t|
      t.references :runbook_version, null: false, foreign_key: true
      t.references :runbook, null: false, foreign_key: true
      t.references :started_by, foreign_key: {to_table: :users}
      t.integer :status, null: false, default: 0
      t.datetime :started_at
      t.datetime :completed_at
      t.timestamps
    end

    create_table :checklist_items do |t|
      t.references :run, null: false, foreign_key: true
      t.integer :position, null: false
      t.string :title, null: false
      t.text :detail
      t.integer :kind, null: false, default: 1
      t.integer :status, null: false, default: 0
      t.text :note
      t.string :estimate
      t.string :command
      t.datetime :started_at
      t.datetime :completed_at
      t.timestamps
    end
    add_index :checklist_items, [:run_id, :position]

    create_table :stars do |t|
      t.references :user, null: false, foreign_key: true
      t.references :runbook, null: false, foreign_key: true
      t.timestamps
    end
    add_index :stars, [:user_id, :runbook_id], unique: true

    create_table :recent_views do |t|
      t.references :user, null: false, foreign_key: true
      t.references :runbook, null: false, foreign_key: true
      t.datetime :viewed_at, null: false
      t.timestamps
    end
    add_index :recent_views, [:user_id, :runbook_id], unique: true
    add_index :recent_views, :viewed_at
  end
end
