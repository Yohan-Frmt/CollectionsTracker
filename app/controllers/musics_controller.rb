class MusicsController < ApplicationController
  before_action :authenticate_user!
  before_action :set_music, only: [:show, :edit, :update, :destroy]

  def autocomplete_title
    query = params[:q].to_s.strip
    if query.present?
      titles = current_user.musics
        .where("title ILIKE ?", "%#{query}%")
        .distinct
        .limit(10)
        .pluck(:title)
      render json: titles
    else
      render json: []
    end
  end

  def autocomplete_artist
    query = params[:q].to_s.strip
    if query.present?
      artists = current_user.musics
        .where("artist ILIKE ?", "%#{query}%")
        .where.not(artist: [nil, ""])
        .distinct
        .limit(10)
        .pluck(:artist)
      render json: artists
    else
      render json: []
    end
  end

  def index
    @musics = current_user.musics.order(created_at: :desc)
  end

  def show
  end

  def new
    @music = current_user.musics.build
  end

  def edit
  end

  def create
    @music = current_user.musics.build(music_params)
    if @music.save
      redirect_to @music, notice: "Music was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @music.update(music_params)
      redirect_to @music, notice: "Music was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @music.destroy
    redirect_to musics_url, notice: "Music was successfully destroyed."
  end

  private

  def set_music
    @music = current_user.musics.find(params[:id])
  end

  def music_params
    params.require(:music).permit(:title, :artist, :status, :rating, :notes)
  end
end
