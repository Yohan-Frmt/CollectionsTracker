class CreateMangas < ActiveRecord::Migration[8.0]
  def change
    create_table :mangas do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :status, null: false
      t.integer :rating
      t.decimal :price_paid, precision: 10, scale: 2
      t.integer :volumes_owned, default: 0
      t.integer :current_chapter, default: 0
      t.integer :condition
      t.integer :format
      t.text :notes
      t.string :author
      t.integer :total_volumes
      t.integer :publication_year
      t.integer :genre
      t.string :publisher
      t.boolean :ongoing, default: true
      t.string :isbn
      t.string :cover_image_url
      t.string :mal_id

      t.timestamps
    end

    add_index :mangas, :title
    add_index :mangas, :author
    add_index :mangas, :status
    add_index :mangas, :genre
    add_index :mangas, :mal_id
    add_index :mangas, [:user_id, :title]
  end
end
