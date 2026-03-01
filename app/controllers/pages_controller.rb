class PagesController < ApplicationController
  def home
    @tags_with_counts = Tag.joins(:plant_tags)
      .select("tags.*, COUNT(plant_tags.id) as plants_count")
      .group("tags.id")
      .order(:name)
  end
end
