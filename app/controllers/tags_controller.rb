class TagsController < ApplicationController
  def autocomplete
    query = params[:q].to_s.strip
    tags = if query.present?
      Tag.where("name ILIKE ?", "%#{Tag.sanitize_sql_like(query)}%")
        .order(:name)
        .limit(10)
    else
      Tag.none
    end

    render json: tags.map { |t| { id: t.id, name: t.name } }
  end
end
