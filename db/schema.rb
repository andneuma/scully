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

ActiveRecord::Schema[8.0].define(version: 2025_10_12_201853) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "action_text_rich_texts", force: :cascade do |t|
    t.string "name", null: false
    t.text "body"
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["record_type", "record_id", "name"], name: "index_action_text_rich_texts_uniqueness", unique: true
  end

  create_table "active_storage_attachments", force: :cascade do |t|
    t.string "name", null: false
    t.string "record_type", null: false
    t.bigint "record_id", null: false
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.string "key", null: false
    t.string "filename", null: false
    t.string "content_type"
    t.text "metadata"
    t.string "service_name", null: false
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.datetime "created_at", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "comment_votes", force: :cascade do |t|
    t.integer "comment_id", null: false
    t.integer "user_id", null: false
    t.integer "vote_type", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["comment_id", "user_id"], name: "index_comment_votes_on_comment_id_and_user_id", unique: true
    t.index ["comment_id"], name: "index_comment_votes_on_comment_id"
    t.index ["user_id"], name: "index_comment_votes_on_user_id"
  end

  create_table "comments", force: :cascade do |t|
    t.integer "school_id", null: false
    t.integer "user_id", null: false
    t.string "title"
    t.text "content"
    t.integer "parent_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["parent_id"], name: "index_comments_on_parent_id"
    t.index ["school_id"], name: "index_comments_on_school_id"
    t.index ["user_id"], name: "index_comments_on_user_id"
  end

  create_table "degrees", force: :cascade do |t|
    t.string "abbreviation", null: false
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["abbreviation"], name: "index_degrees_on_abbreviation", unique: true
  end

  create_table "demand_statistics", force: :cascade do |t|
    t.bigint "school_id", null: false
    t.string "school_year", null: false
    t.integer "available_spots"
    t.integer "first_choices"
    t.date "data_updated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id", "school_year"], name: "index_demand_statistics_on_school_id_and_school_year", unique: true
    t.index ["school_id"], name: "index_demand_statistics_on_school_id"
  end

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

  create_table "personal_notes", force: :cascade do |t|
    t.string "title"
    t.boolean "public", default: false
    t.bigint "school_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.jsonb "shared_with_emails", default: []
    t.index ["school_id"], name: "index_personal_notes_on_school_id"
    t.index ["user_id"], name: "index_personal_notes_on_user_id"
  end

  create_table "school_degrees", force: :cascade do |t|
    t.bigint "school_id", null: false
    t.bigint "degree_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["degree_id"], name: "index_school_degrees_on_degree_id"
    t.index ["school_id", "degree_id"], name: "index_school_degrees_on_school_id_and_degree_id", unique: true
    t.index ["school_id"], name: "index_school_degrees_on_school_id"
  end

  create_table "school_school_types", force: :cascade do |t|
    t.bigint "school_id", null: false
    t.bigint "school_type_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["school_id", "school_type_id"], name: "index_school_school_types_on_school_id_and_school_type_id", unique: true
    t.index ["school_id"], name: "index_school_school_types_on_school_id"
    t.index ["school_type_id"], name: "index_school_school_types_on_school_type_id"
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

  create_table "school_type_degrees", force: :cascade do |t|
    t.bigint "school_type_id", null: false
    t.bigint "degree_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["degree_id"], name: "index_school_type_degrees_on_degree_id"
    t.index ["school_type_id", "degree_id"], name: "index_school_type_degrees_on_school_type_id_and_degree_id", unique: true
    t.index ["school_type_id"], name: "index_school_type_degrees_on_school_type_id"
  end

  create_table "school_types", force: :cascade do |t|
    t.string "name", null: false
    t.text "text", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_school_types_on_name", unique: true
  end

  create_table "schools", force: :cascade do |t|
    t.string "name"
    t.text "address"
    t.string "school_website"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "open_school_date"
    t.text "school_websites_open_school", default: [], array: true
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.string "telephone"
    t.string "email"
    t.string "postal_code"
    t.string "district"
    t.string "street"
    t.string "city"
    t.string "country"
    t.integer "students_count"
    t.boolean "federal", default: false, null: false
    t.point "location"
    t.text "degrees_override", comment: "Array of degree IDs to override school_type's default degrees"
    t.integer "teachers_count"
    t.jsonb "students_stats_data"
    t.jsonb "teachers_stats_data"
    t.text "school_websites_sources", default: [], array: true
    t.string "specialization"
    t.string "school_base_data_website"
    t.string "berlin_school_id"
    t.index ["berlin_school_id"], name: "index_schools_on_berlin_school_id", unique: true
    t.index ["location"], name: "index_schools_on_location", using: :gist
    t.index ["name", "latitude", "longitude"], name: "index_schools_on_name_and_coordinates", unique: true, where: "((latitude IS NOT NULL) AND (longitude IS NOT NULL))"
    t.index ["school_base_data_website"], name: "index_schools_on_school_base_data_website"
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

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "comment_votes", "comments"
  add_foreign_key "comment_votes", "users"
  add_foreign_key "comments", "comments", column: "parent_id"
  add_foreign_key "comments", "schools"
  add_foreign_key "comments", "users"
  add_foreign_key "demand_statistics", "schools"
  add_foreign_key "matches", "schools"
  add_foreign_key "personal_notes", "schools"
  add_foreign_key "personal_notes", "users"
  add_foreign_key "school_degrees", "degrees"
  add_foreign_key "school_degrees", "schools"
  add_foreign_key "school_school_types", "school_types"
  add_foreign_key "school_school_types", "schools"
  add_foreign_key "school_tags", "schools"
  add_foreign_key "school_tags", "tags"
  add_foreign_key "school_type_degrees", "degrees"
  add_foreign_key "school_type_degrees", "school_types"
  add_foreign_key "subscriptions", "schools"
  add_foreign_key "subscriptions", "users"
end
