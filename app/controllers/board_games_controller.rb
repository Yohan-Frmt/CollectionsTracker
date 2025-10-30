class BoardGamesController < ApplicationController
  before_action :authenticate_user!
  before_action :set_board_game, only: [:show, :edit, :update, :destroy]

  def autocomplete_title
    query = params[:q].to_s.strip
    if query.present?
      titles = current_user.board_games
        .where("title ILIKE ?", "%#{query}%")
        .distinct
        .limit(10)
        .pluck(:title)
      render json: titles
    else
      render json: []
    end
  end

  def autocomplete_designer
    query = params[:q].to_s.strip
    if query.present?
      designers = current_user.board_games
        .where("designer ILIKE ?", "%#{query}%")
        .where.not(designer: [nil, ""])
        .distinct
        .limit(10)
        .pluck(:designer)
      render json: designers
    else
      render json: []
    end
  end

  def index
    @board_games = current_user.board_games.order(created_at: :desc)
  end

  def show
  end

  def new
    @board_game = current_user.board_games.build
  end

  def edit
  end

  def create
    @board_game = current_user.board_games.build(board_game_params)
    if @board_game.save
      redirect_to @board_game, notice: "Board game was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @board_game.update(board_game_params)
      redirect_to @board_game, notice: "Board game was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @board_game.destroy
    redirect_to board_games_url, notice: "Board game was successfully destroyed."
  end

  private

  def set_board_game
    @board_game = current_user.board_games.find(params[:id])
  end

  def board_game_params
    params.require(:board_game).permit(:title, :designer, :status, :rating, :notes)
  end
end
