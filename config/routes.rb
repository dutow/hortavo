Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  resources :plant_families, only: [:show, :edit, :update] do
    resources :names, controller: "plant_family_names", only: [:create, :destroy] do
      member do
        patch :set_primary
      end
    end
  end

  resources :plants, only: [:index, :show, :new, :create, :edit, :update] do
    collection do
      get :search
      get :autocomplete
    end
    resources :names, controller: "plant_names", only: [:create, :destroy] do
      member do
        patch :set_primary
      end
    end
    resources :varieties, only: [:show, :new, :create, :edit, :update] do
      resources :names, controller: "variety_names", only: [:create, :destroy] do
        member do
          patch :set_primary
        end
      end
    end
    resources :companion_plantings, only: [:create, :destroy]
    resources :succession_plantings, only: [:create, :destroy]
    resources :plant_tags, only: [:create, :destroy]
  end

  resources :tags, only: [] do
    collection do
      get :autocomplete
    end
  end

  resources :llm_varieties, only: [:new, :create]

  root "pages#home"
end
