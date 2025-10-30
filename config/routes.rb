Rails.application.routes.draw do
  resources :mangas do
    collection do
      get :autocomplete
    end
  end

  resources :books do
    collection do
      get :autocomplete_title
      get :autocomplete_author
    end
  end

  resources :board_games do
    collection do
      get :autocomplete_title
      get :autocomplete_designer
    end
  end

  resources :musics do
    collection do
      get :autocomplete_title
      get :autocomplete_artist
    end
  end

  devise_for :users, sign_out_via: [:delete, :get]

  get 'stats', to: 'stats#index', as: :stats

  get "up" => "rails/health#show", :as => :rails_health_check
  root "home#index"
end
