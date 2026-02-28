require "rails_helper"

RSpec.describe "Name Management", type: :system do
  before do
    driven_by :selenium_firefox_headless
  end

  it "adds a name to a plant from the edit page" do
    plant = create(:plant, name: "Tomato", name_language: :en)
    visit edit_plant_path(plant)

    # Should show existing name
    expect(page).to have_content("Tomato")

    # Add a new name
    within ".names-management__add" do
      fill_in "plant_name[name]", with: "Tomate"
      select "Portuguese", from: "plant_name[language]"
      click_button "Add name"
    end

    expect(page).to have_content("Name added")
    expect(page).to have_content("Tomate")
  end

  it "sets a name as primary" do
    plant = create(:plant, name: "Tomato", name_language: :en)
    plant.names.create!(name: "Love Apple", language: :en)

    visit edit_plant_path(plant)

    # Find the "Set primary" button for "Love Apple" and click it
    within ".names-list" do
      love_apple_item = find(".names-list__item", text: "Love Apple")
      within(love_apple_item) do
        click_button "Set primary"
      end
    end

    expect(page).to have_content("Primary name updated")
  end

  it "removes a name" do
    plant = create(:plant, name: "Tomato", name_language: :en)
    plant.names.create!(name: "Love Apple", language: :en)

    visit edit_plant_path(plant)

    within ".names-list" do
      love_apple_item = find(".names-list__item", text: "Love Apple")
      within(love_apple_item) do
        accept_confirm do
          click_button "Remove"
        end
      end
    end

    expect(page).to have_content("Name removed")
    expect(page).not_to have_content("Love Apple")
  end
end
