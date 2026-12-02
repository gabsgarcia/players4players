Rails.application.routes.draw do
  devise_for :users
  resource :guest_session, only: :create
  root to: 'pages#home'

  resources :profiles, only: %i[new create]
  resources :dashboards, only: %i[index]
  resources :game_sessions, only: %i[show index new create edit update destroy] do
    # Join (POST) or leave (DELETE) a session as the signed-in player
    resource :membership, controller: :games_session_lists, only: %i[create destroy]
  end
  resources :games_session_lists, only: :index

  resources :chatrooms, only: %i[new create show index] do
    resources :messages, only: :create
  end

  resources :games, only: %i[index show] do
    resources :ratings, only: [:create]
  end
  resources :games_lists
  get "my_games_list", to: "games_lists#my_games_list", as: :my_games_list

  # For details on the DSL available within this file, see https://guides.rubyonrails.org/routing.html
end
