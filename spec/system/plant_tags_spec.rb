require "rails_helper"

RSpec.describe "Plant Tags", type: :system do
  before do
    driven_by :selenium_firefox_headless
  end

  describe "tag management on plant show page" do
    it "displays existing tags" do
      plant = create(:plant, name: "Tomato")
      tag = Tag.create!(name: "vegetable")
      PlantTag.create!(plant: plant, tag: tag)

      visit plant_path(plant)
      expect(page).to have_content("vegetable")
    end

    it "adds a tag to a plant" do
      plant = create(:plant, name: "Tomato")
      Tag.create!(name: "vegetable")

      visit plant_path(plant)
      within(".tag-add-form") do
        fill_in "tag[name]", with: "vegetable"
        click_button "Add"
      end

      expect(page).to have_content("Tag added")
      expect(page).to have_content("vegetable")
    end

    it "removes a tag from a plant" do
      plant = create(:plant, name: "Tomato")
      tag = Tag.create!(name: "vegetable")
      PlantTag.create!(plant: plant, tag: tag)

      visit plant_path(plant)
      accept_confirm do
        find(".tag-chip__remove").click
      end

      expect(page).to have_content("Tag removed")
    end
  end

  describe "tag filtering on index page" do
    it "filters plants by clicking a tag" do
      herb_tag = Tag.create!(name: "herb")
      veggie_tag = Tag.create!(name: "vegetable")

      basil = create(:plant, name: "Basil")
      PlantTag.create!(plant: basil, tag: herb_tag)

      tomato = create(:plant, name: "Tomato")
      PlantTag.create!(plant: tomato, tag: veggie_tag)

      visit plants_path
      click_link "herb"

      expect(page).to have_content("Basil")
      expect(page).not_to have_content("Tomato")
    end
  end
end
