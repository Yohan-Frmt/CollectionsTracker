class MangasController < ApplicationController
  before_action :authenticate_user!
  before_action :set_manga, only: [:show, :edit, :update, :destroy]

  def index
    @mangas = current_user.mangas.recent

    @mangas = @mangas.by_status(params[:status]) if params[:status].present?
    @mangas = @mangas.by_genre(params[:genre]) if params[:genre].present?
    @mangas = @mangas.by_author(params[:author]) if params[:author].present?
  end

  def show
  end

  def new
    @manga = current_user.mangas.build
  end

  def edit
  end

  def create
    @manga = current_user.mangas.build(manga_params)
    if @manga.save
      redirect_to @manga, notice: "Manga was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def update
    if @manga.update(manga_params)
      redirect_to @manga, notice: "Manga was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @manga.destroy
    redirect_to mangas_url, notice: "Manga was successfully destroyed."
  end

  def autocomplete
    if params[:query].present?
      results = MangaApiService.search(params[:query])
      puts results.inspect
      render json: results
    end
  end


  private

  def set_manga
    @manga = current_user.mangas.find(params[:id])
  end

  def manga_params
    params.require(:manga).permit(
      :title, :author, :status, :rating, :price_paid,
      :volumes_owned, :total_volumes, :current_chapter,
      :publication_year, :condition, :format, :genre,
      :publisher, :ongoing, :notes, :isbn, :cover_image_url, :mal_id
    )
  end
end
