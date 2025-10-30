class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
    :recoverable, :rememberable, :validatable

  has_many :mangas, dependent: :destroy
  has_many :books, dependent: :destroy
  has_many :board_games, dependent: :destroy
  has_many :musics, dependent: :destroy
end
