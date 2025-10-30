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

ActiveRecord::Schema[8.0].define(version: 2025_10_19_215503) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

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

  create_table "board_games", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.string "status", null: false
    t.integer "rating"
    t.decimal "price_paid", precision: 10, scale: 2
    t.integer "times_played", default: 0
    t.integer "condition"
    t.integer "category"
    t.text "notes"
    t.boolean "expansion", default: false
    t.string "language"
    t.string "designer"
    t.string "publisher"
    t.integer "publication_year"
    t.integer "min_players"
    t.integer "max_players"
    t.integer "min_playtime"
    t.integer "max_playtime"
    t.integer "complexity"
    t.string "bgg_id"
    t.decimal "bgg_rating", precision: 3, scale: 2
    t.string "cover_image_url"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bgg_id"], name: "index_board_games_on_bgg_id"
    t.index ["category"], name: "index_board_games_on_category"
    t.index ["designer"], name: "index_board_games_on_designer"
    t.index ["publisher"], name: "index_board_games_on_publisher"
    t.index ["status"], name: "index_board_games_on_status"
    t.index ["title"], name: "index_board_games_on_title"
    t.index ["user_id", "title"], name: "index_board_games_on_user_id_and_title"
    t.index ["user_id"], name: "index_board_games_on_user_id"
  end

  create_table "books", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.string "status", null: false
    t.integer "rating"
    t.decimal "price_paid", precision: 10, scale: 2
    t.integer "current_page", default: 0
    t.integer "condition"
    t.integer "format"
    t.integer "genre"
    t.string "language", default: "English"
    t.date "started_reading_at"
    t.date "finished_reading_at"
    t.text "notes"
    t.boolean "signed", default: false
    t.boolean "first_edition", default: false
    t.string "author", null: false
    t.integer "pages"
    t.integer "publication_year"
    t.string "publisher"
    t.string "isbn"
    t.string "isbn13"
    t.string "cover_image_url"
    t.string "google_books_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author"], name: "index_books_on_author"
    t.index ["genre"], name: "index_books_on_genre"
    t.index ["google_books_id"], name: "index_books_on_google_books_id"
    t.index ["isbn"], name: "index_books_on_isbn"
    t.index ["isbn13"], name: "index_books_on_isbn13"
    t.index ["status"], name: "index_books_on_status"
    t.index ["title"], name: "index_books_on_title"
    t.index ["user_id", "title"], name: "index_books_on_user_id_and_title"
    t.index ["user_id"], name: "index_books_on_user_id"
  end

  create_table "mangas", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.string "status", null: false
    t.integer "rating"
    t.decimal "price_paid", precision: 10, scale: 2
    t.integer "volumes_owned", default: 0
    t.integer "current_chapter", default: 0
    t.integer "condition"
    t.integer "format"
    t.text "notes"
    t.string "author"
    t.integer "total_volumes"
    t.integer "publication_year"
    t.integer "genre"
    t.string "publisher"
    t.boolean "ongoing", default: true
    t.string "isbn"
    t.string "cover_image_url"
    t.string "mal_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["author"], name: "index_mangas_on_author"
    t.index ["genre"], name: "index_mangas_on_genre"
    t.index ["mal_id"], name: "index_mangas_on_mal_id"
    t.index ["status"], name: "index_mangas_on_status"
    t.index ["title"], name: "index_mangas_on_title"
    t.index ["user_id", "title"], name: "index_mangas_on_user_id_and_title"
    t.index ["user_id"], name: "index_mangas_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  create_table "musics", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "title", null: false
    t.string "status", null: false
    t.integer "rating"
    t.decimal "price_paid", precision: 10, scale: 2
    t.integer "condition"
    t.integer "format"
    t.boolean "first_pressing", default: false
    t.text "notes"
    t.integer "rpm"
    t.string "artist", null: false
    t.integer "release_year"
    t.string "genre"
    t.string "label"
    t.string "catalog_number"
    t.string "cover_image_url"
    t.string "country"
    t.string "discogs_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["artist"], name: "index_musics_on_artist"
    t.index ["discogs_id"], name: "index_musics_on_discogs_id"
    t.index ["genre"], name: "index_musics_on_genre"
    t.index ["status"], name: "index_musics_on_status"
    t.index ["title"], name: "index_musics_on_title"
    t.index ["user_id", "artist"], name: "index_musics_on_user_id_and_artist"
    t.index ["user_id"], name: "index_musics_on_user_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "board_games", "users"
  add_foreign_key "books", "users"
  add_foreign_key "mangas", "users"
  add_foreign_key "musics", "users"
end
