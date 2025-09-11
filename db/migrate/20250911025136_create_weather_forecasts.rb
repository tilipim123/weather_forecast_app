class CreateWeatherForecasts < ActiveRecord::Migration[7.2]
  def change
    create_table :weather_forecasts do |t|
      t.string :zipcode, null: false
      t.text :address
      t.decimal :current_temp, precision: 5, scale: 2
      t.decimal :high_temp, precision: 5, scale: 2
      t.decimal :low_temp, precision: 5, scale: 2
      t.string :description
      t.string :condition
      t.integer :humidity
      t.decimal :wind_speed, precision: 5, scale: 2
      t.string :country_code, default: 'US'
      t.decimal :latitude, precision: 10, scale: 6
      t.decimal :longitude, precision: 10, scale: 6
      t.datetime :cached_at
      t.json :raw_data

      t.timestamps
    end

    add_index :weather_forecasts, :zipcode
    add_index :weather_forecasts, :cached_at
    add_index :weather_forecasts, [ :zipcode, :country_code ], unique: true
  end
end
