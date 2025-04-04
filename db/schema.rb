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

ActiveRecord::Schema[7.2].define(version: 2025_04_04_092648) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

  create_table "companies", force: :cascade do |t|
    t.string "name"
    t.string "website"
    t.string "location"
    t.bigint "industry_id", null: false
    t.bigint "key_problem_id", null: false
    t.bigint "personalization_tone_id", null: false
    t.bigint "custom_tone_id", null: false
    t.bigint "user_id", null: false
    t.bigint "personalization_intro_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["custom_tone_id"], name: "index_companies_on_custom_tone_id"
    t.index ["industry_id"], name: "index_companies_on_industry_id"
    t.index ["key_problem_id"], name: "index_companies_on_key_problem_id"
    t.index ["personalization_intro_id"], name: "index_companies_on_personalization_intro_id"
    t.index ["personalization_tone_id"], name: "index_companies_on_personalization_tone_id"
    t.index ["user_id"], name: "index_companies_on_user_id"
  end

  create_table "custom_tones", force: :cascade do |t|
    t.string "name"
    t.bigint "personalization_tone_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["personalization_tone_id"], name: "index_custom_tones_on_personalization_tone_id"
  end

  create_table "industries", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "key_problems", force: :cascade do |t|
    t.string "name"
    t.bigint "industry_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["industry_id"], name: "index_key_problems_on_industry_id"
  end

  create_table "personalization_intros", force: :cascade do |t|
    t.string "name"
    t.integer "count"
    t.bigint "company_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_personalization_intros_on_company_id"
  end

  create_table "personalization_limits", force: :cascade do |t|
    t.string "name"
    t.integer "character_limit"
    t.bigint "personalization_intro_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["personalization_intro_id"], name: "index_personalization_limits_on_personalization_intro_id"
  end

  create_table "personalization_tones", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "priority_rankings", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.string "name"
    t.integer "weightage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_priority_rankings_on_company_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email"
    t.string "password_digest"
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.boolean "email_verified", default: false
    t.string "verification_token"
    t.boolean "is_onboarded", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  add_foreign_key "companies", "custom_tones"
  add_foreign_key "companies", "industries"
  add_foreign_key "companies", "key_problems"
  add_foreign_key "companies", "personalization_intros"
  add_foreign_key "companies", "personalization_tones"
  add_foreign_key "companies", "users"
  add_foreign_key "custom_tones", "personalization_tones"
  add_foreign_key "key_problems", "industries"
  add_foreign_key "personalization_limits", "personalization_intros"
  add_foreign_key "priority_rankings", "companies"
end
