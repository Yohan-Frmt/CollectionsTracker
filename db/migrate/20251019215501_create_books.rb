class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    create_table :books do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :status, null: false
      t.integer :rating
      t.decimal :price_paid, precision: 10, scale: 2
      t.integer :current_page, default: 0
      t.integer :condition
      t.integer :format
      t.integer :genre
      t.string :language, default: "English"
      t.date :started_reading_at
      t.date :finished_reading_at
      t.text :notes
      t.boolean :signed, default: false
      t.boolean :first_edition, default: false
      t.string :author, null: false
      t.integer :pages
      t.integer :publication_year
      t.string :publisher
      t.string :isbn
      t.string :isbn13
      t.string :cover_image_url
      t.string :google_books_id

      t.timestamps
    end

    add_index :books, :title
    add_index :books, :author
    add_index :books, :status
    add_index :books, :genre
    add_index :books, :isbn
    add_index :books, :isbn13
    add_index :books, :google_books_id
    add_index :books, [:user_id, :title]
  end
end
