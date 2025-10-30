class CreateMusics < ActiveRecord::Migration[8.0]
  def change
    create_table :musics do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :status, null: false
      t.integer :rating
      t.decimal :price_paid, precision: 10, scale: 2
      t.integer :condition
      t.integer :format
      t.boolean :first_pressing, default: false
      t.text :notes
      t.integer :rpm
      t.string :artist, null: false
      t.integer :release_year
      t.string :genre
      t.string :label
      t.string :catalog_number
      t.string :cover_image_url
      t.string :country
      t.string :discogs_id

      t.timestamps
    end

    add_index :musics, :title
    add_index :musics, :artist
    add_index :musics, :status
    add_index :musics, :genre
    add_index :musics, :discogs_id
    add_index :musics, [:user_id, :artist]
  end
end
