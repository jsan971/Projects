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

ActiveRecord::Schema[8.1].define(version: 2026_12_05_140000) do
  create_table "adoption_applications", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "pet_id", null: false
    t.string "status", default: "Submitted"
    t.string "housing_type"
    t.text "household_description"
    t.text "previous_pet_experience"
    t.text "additional_comments"
    t.datetime "submitted_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["pet_id"], name: "index_adoption_applications_on_pet_id"
    t.index ["user_id"], name: "index_adoption_applications_on_user_id"
  end

  create_table "favorites", force: :cascade do |t|
    t.integer "user_id", null: false
    t.integer "pet_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "pet_id"], name: "index_favorites_on_user_id_and_pet_id", unique: true
  end

  create_table "pets", force: :cascade do |t|
    t.integer "shelter_id", null: false
    t.string "name", null: false
    t.string "species", null: false
    t.string "breed"
    t.integer "age"
    t.string "sex"
    t.string "size"
    t.text "description"
    t.string "adoption_status", null: false
    t.string "image_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["adoption_status"], name: "index_pets_on_adoption_status"
    t.index ["shelter_id"], name: "index_pets_on_shelter_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "shelters", force: :cascade do |t|
    t.string "name", null: false
    t.string "address"
    t.string "phone"
    t.string "email"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "shelters_users", id: false, force: :cascade do |t|
    t.bigint "shelter_id", null: false
    t.bigint "user_id", null: false
    t.index ["shelter_id", "user_id"], name: "index_shelters_users_on_shelter_id_and_user_id", unique: true
    t.index ["user_id", "shelter_id"], name: "index_shelters_users_on_user_id_and_shelter_id"
  end

  create_table "users", force: :cascade do |t|
    t.bigint "shelter_id"
    t.string "name", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "role", default: "adopter", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["shelter_id"], name: "index_users_on_shelter_id"
  end

  add_foreign_key "adoption_applications", "pets"
  add_foreign_key "adoption_applications", "users"
  add_foreign_key "favorites", "pets"
  add_foreign_key "favorites", "users"
  add_foreign_key "pets", "shelters"
  add_foreign_key "sessions", "users"
  add_foreign_key "users", "shelters"
end
