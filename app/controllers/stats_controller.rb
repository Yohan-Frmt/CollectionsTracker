class StatsController < ApplicationController
  before_action :authenticate_user!

  def index
    mangas = current_user.mangas
    books = current_user.books
    board_games = current_user.board_games
    musics = current_user.musics
    @counts_by_type = {
      mangas: mangas.count,
      books: books.count,
      board_games: board_games.count,
      musics: musics.count
    }
    @total_items = @counts_by_type.values.sum
    @total_value_by_type = {
      mangas: mangas.where.not(price_paid: nil).sum(:price_paid),
      books: books.where.not(price_paid: nil).sum(:price_paid),
      board_games: board_games.where.not(price_paid: nil).sum(:price_paid),
      musics: musics.where.not(price_paid: nil).sum(:price_paid)
    }
    @total_value_all = @total_value_by_type.values.compact.sum
    @average_rating_by_type = {
      mangas: mangas.where.not(rating: nil).average(:rating),
      books: books.where.not(rating: nil).average(:rating),
      board_games: board_games.where.not(rating: nil).average(:rating),
      musics: musics.where.not(rating: nil).average(:rating)
    }
    ratings_sum = [
      mangas.where.not(rating: nil).sum(:rating),
      books.where.not(rating: nil).sum(:rating),
      board_games.where.not(rating: nil).sum(:rating),
      musics.where.not(rating: nil).sum(:rating)
    ].sum
    ratings_count = [
      mangas.where.not(rating: nil).count,
      books.where.not(rating: nil).count,
      board_games.where.not(rating: nil).count,
      musics.where.not(rating: nil).count
    ].sum

    @average_rating_all = ratings_count.positive? ? (ratings_sum.to_f / ratings_count) : nil
    @by_status = mangas.group(:status).count
    @by_genre = mangas.group(:genre).count
    @total_mangas = mangas.count
    @total_volumes = mangas.total_volumes
    @total_value = mangas.total_value
    @average_rating = mangas.average_rating
  end
end
