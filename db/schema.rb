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

ActiveRecord::Schema[7.2].define(version: 2025_09_11_025136) do
  create_table "weather_forecasts", force: :cascade do |t|
    t.string "zipcode", null: false
    t.text "address"
    t.decimal "current_temp", precision: 5, scale: 2
    t.decimal "high_temp", precision: 5, scale: 2
    t.decimal "low_temp", precision: 5, scale: 2
    t.string "description"
    t.string "condition"
    t.integer "humidity"
    t.decimal "wind_speed", precision: 5, scale: 2
    t.string "country_code", default: "US"
    t.decimal "latitude", precision: 10, scale: 6
    t.decimal "longitude", precision: 10, scale: 6
    t.datetime "cached_at"
    t.json "raw_data"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["cached_at"], name: "index_weather_forecasts_on_cached_at"
    t.index ["zipcode", "country_code"], name: "index_weather_forecasts_on_zipcode_and_country_code", unique: true
    t.index ["zipcode"], name: "index_weather_forecasts_on_zipcode"
  end
end
