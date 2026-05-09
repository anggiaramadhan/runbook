Rails.application.routes.draw do
  get "up" => "rails/health#show", :as => :rails_health_check

  resources :runbooks, only: [:index, :show, :new, :create, :edit, :update] do
    resource :draft, only: [:update], controller: "drafts"
    resources :runs, only: [:create, :show]
    member do
      post :publish
    end
  end

  resources :runs, only: [] do
    resources :checklist_items, only: [:update]
  end

  resource :search, only: [:show], controller: "search"
  resources :tags, only: [:index]

  root "runbooks#index"
end
