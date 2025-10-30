class CreateBoardGames < ActiveRecord::Migration[8.0]
  def change
    create_table :board_games do |t|
      t.references :user, null: false, foreign_key: true
      t.string :title, null: false
      t.string :status, null: false
      t.integer :rating
      t.decimal :price_paid, precision: 10, scale: 2
      t.integer :times_played, default: 0
      t.integer :condition
      t.integer :category
      t.text :notes
      t.boolean :expansion, default: false
      t.string :language
      t.string :designer
      t.string :publisher
      t.integer :publication_year
      t.integer :min_players
      t.integer :max_players
      t.integer :min_playtime
      t.integer :max_playtime
      t.integer :complexity
      t.string :bgg_id
      t.decimal :bgg_rating, precision: 3, scale: 2
      t.string :cover_image_url

      t.timestamps
    end

    add_index :board_games, :title
    add_index :board_games, :designer
    add_index :board_games, :publisher
    add_index :board_games, :status
    add_index :board_games, :category
    add_index :board_games, :bgg_id
    add_index :board_games, [:user_id, :title]
  end
end
