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

ActiveRecord::Schema[8.0].define(version: 2025_10_02_215953) do
  create_table "matches", force: :cascade do |t|
    t.integer "school_id", null: false
    t.string "phrase"
    t.datetime "found_at"
    t.string "url"
    t.boolean "notified"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id"], name: "index_matches_on_school_id"
  end

  create_table "school_tags", force: :cascade do |t|
    t.integer "school_id", null: false
    t.integer "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id", "tag_id"], name: "index_school_tags_on_school_id_and_tag_id", unique: true
    t.index ["school_id"], name: "index_school_tags_on_school_id"
    t.index ["tag_id"], name: "index_school_tags_on_tag_id"
  end

  create_table "school_types", force: :cascade do |t|
    t.string "name", null: false
    t.text "text", null: false
    t.boolean "federal", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_school_types_on_name", unique: true
  end

  create_table "schools", force: :cascade do |t|
    t.string "name"
    t.text "address"
    t.string "website"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "school_type_id"
    t.string "open_school_date"
    t.string "website_dates"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.index ["school_type_id"], name: "index_schools_on_school_type_id"
  end

  create_table "subscriptions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "school_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id"], name: "index_subscriptions_on_school_id"
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_tags_on_name", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "password_digest"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "matches", "schools"
  add_foreign_key "school_tags", "schools"
  add_foreign_key "school_tags", "tags"
  add_foreign_key "schools", "school_types"
  add_foreign_key "subscriptions", "schools"
  add_foreign_key "subscriptions", "users"
end
