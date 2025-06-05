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

ActiveRecord::Schema[7.2].define(version: 2025_06_05_074451) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "plpgsql"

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

  create_table "blacklisted_tokens", force: :cascade do |t|
    t.string "token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "campaigns", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "name"
    t.string "status"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "is_csv", default: false
    t.index ["user_id"], name: "index_campaigns_on_user_id"
  end

  create_table "companies", force: :cascade do |t|
    t.string "name"
    t.string "website"
    t.string "location"
    t.bigint "industry_id", null: false
    t.string "key_problem"
    t.string "personalization_count"
    t.bigint "personalization_tone_id", null: false
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "linkedin_url"
    t.index ["industry_id"], name: "index_companies_on_industry_id"
    t.index ["personalization_tone_id"], name: "index_companies_on_personalization_tone_id"
    t.index ["user_id"], name: "index_companies_on_user_id"
  end

  create_table "companies_custom_tones", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "custom_tone_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_companies_custom_tones_on_company_id"
    t.index ["custom_tone_id"], name: "index_companies_custom_tones_on_custom_tone_id"
  end

  create_table "companies_priority_rankings", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "priority_ranking_id", null: false
    t.integer "weightage"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_companies_priority_rankings_on_company_id"
    t.index ["priority_ranking_id"], name: "index_companies_priority_rankings_on_priority_ranking_id"
  end

  create_table "csv_column_mappings", force: :cascade do |t|
    t.string "csv_column_name"
    t.string "linkedin_field"
    t.bigint "campaign_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["campaign_id"], name: "index_csv_column_mappings_on_campaign_id"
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
    t.boolean "is_default", default: false
  end

  create_table "leads", force: :cascade do |t|
    t.string "linkedin_url"
    t.string "first_name"
    t.string "last_name"
    t.string "full_name"
    t.string "headline"
    t.string "location"
    t.text "about"
    t.string "email"
    t.string "mobile"
    t.jsonb "experiences"
    t.string "company_name"
    t.string "designation"
    t.string "title"
    t.bigint "campaign_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "post_1"
    t.string "post_2"
    t.string "post_3"
    t.string "post_4"
    t.string "post_5"
    t.string "error_message"
    t.integer "openai_hits_count", default: 0
    t.string "linkedin_profile_image_url"
    t.index ["campaign_id"], name: "index_leads_on_campaign_id"
  end

  create_table "linkedin_profiles", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "linkedin_url"
    t.string "first_name"
    t.string "last_name"
    t.string "full_name"
    t.string "headline"
    t.string "location"
    t.text "about"
    t.string "email"
    t.string "mobile"
    t.jsonb "experiences"
    t.string "company_name"
    t.string "designation"
    t.string "title"
    t.bigint "campaign_id"
    t.string "post_1"
    t.string "post_2"
    t.string "post_3"
    t.string "post_4"
    t.string "post_5"
    t.string "error_message"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_linkedin_profiles_on_user_id"
  end

  create_table "personalization_instructions", force: :cascade do |t|
    t.text "instructions"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "message_type"
  end

  create_table "personalization_limits", force: :cascade do |t|
    t.string "name"
    t.bigint "company_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "message_type"
    t.index ["company_id"], name: "index_personalization_limits_on_company_id"
  end

  create_table "personalization_messages", force: :cascade do |t|
    t.string "content"
    t.bigint "lead_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["lead_id"], name: "index_personalization_messages_on_lead_id"
  end

  create_table "personalization_tones", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "plans", force: :cascade do |t|
    t.string "name"
    t.decimal "monthly_price"
    t.decimal "yearly_price"
    t.integer "credits"
    t.text "features", array: true
    t.boolean "default", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_monthly_price_id"
    t.string "stripe_yearly_price_id"
    t.text "description"
  end

  create_table "priority_rankings", force: :cascade do |t|
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "subscriptions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "plan_id", null: false
    t.string "status"
    t.datetime "start_date"
    t.datetime "end_date"
    t.string "billing_cycle"
    t.integer "credits_limit"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "stripe_subscription_id"
    t.datetime "canceled_at"
    t.index ["plan_id"], name: "index_subscriptions_on_plan_id"
    t.index ["user_id"], name: "index_subscriptions_on_user_id"
  end

  create_table "ticket_messages", force: :cascade do |t|
    t.text "message", null: false
    t.bigint "ticket_id", null: false
    t.bigint "sender_id", null: false
    t.bigint "receiver_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["receiver_id"], name: "index_ticket_messages_on_receiver_id"
    t.index ["sender_id"], name: "index_ticket_messages_on_sender_id"
    t.index ["ticket_id"], name: "index_ticket_messages_on_ticket_id"
  end

  create_table "tickets", force: :cascade do |t|
    t.string "title"
    t.text "description"
    t.integer "status", default: 0
    t.bigint "user_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_tickets_on_user_id"
  end

  create_table "user_personalized_messages", force: :cascade do |t|
    t.boolean "like_status"
    t.bigint "user_id", null: false
    t.bigint "personalization_message_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["personalization_message_id"], name: "index_user_personalized_messages_on_personalization_message_id"
    t.index ["user_id"], name: "index_user_personalized_messages_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "first_name"
    t.string "last_name"
    t.string "email"
    t.string "password_digest"
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.boolean "email_verified", default: false
    t.string "verification_token"
    t.boolean "is_onboarded", default: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "billing_name"
    t.string "billing_email"
    t.string "billing_city"
    t.string "billing_address_line1"
    t.string "billing_zipcode"
    t.string "billing_country"
    t.string "billing_state"
    t.string "stripe_customer_id"
    t.integer "credits_remaining", default: 0
    t.integer "total_credits"
    t.string "role"
    t.integer "discount_percentage", default: 0
    t.string "google_uid"
    t.datetime "last_activity_at"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "campaigns", "users"
  add_foreign_key "companies", "industries"
  add_foreign_key "companies", "personalization_tones"
  add_foreign_key "companies", "users", on_delete: :cascade
  add_foreign_key "companies_custom_tones", "companies", on_delete: :cascade
  add_foreign_key "companies_custom_tones", "custom_tones"
  add_foreign_key "companies_priority_rankings", "companies", on_delete: :cascade
  add_foreign_key "companies_priority_rankings", "priority_rankings"
  add_foreign_key "csv_column_mappings", "campaigns"
  add_foreign_key "custom_tones", "personalization_tones"
  add_foreign_key "leads", "campaigns", on_delete: :cascade
  add_foreign_key "linkedin_profiles", "users"
  add_foreign_key "personalization_limits", "companies", on_delete: :cascade
  add_foreign_key "personalization_messages", "leads"
  add_foreign_key "subscriptions", "plans"
  add_foreign_key "subscriptions", "users"
  add_foreign_key "ticket_messages", "tickets"
  add_foreign_key "ticket_messages", "users", column: "receiver_id"
  add_foreign_key "ticket_messages", "users", column: "sender_id"
  add_foreign_key "tickets", "users"
  add_foreign_key "user_personalized_messages", "personalization_messages"
  add_foreign_key "user_personalized_messages", "users"
end
