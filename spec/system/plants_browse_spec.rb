require "rails_helper"

RSpec.describe "Plants Browse", type: :system do
  before do
    driven_by :selenium_firefox_headless

    family = create(:plant_family, name: "Solanaceae", name_language: :la)
    create(:plant, plant_family: family, name: "Tomato", name_language: :en)
    create(:plant, plant_family: family, name: "Pepper", name_language: :en)

    family2 = create(:plant_family, name: "Cucurbitaceae", name_language: :la)
    create(:plant, plant_family: family2, name: "Cucumber", name_language: :en)
  end

  it "displays plants grouped by family" do
    visit plants_path
    expect(page).to have_content("Solanaceae")
    expect(page).to have_content("Tomato")
    expect(page).to have_content("Pepper")
    expect(page).to have_content("Cucurbitaceae")
    expect(page).to have_content("Cucumber")
  end

  it "navigates to plant detail" do
    visit plants_path
    click_link "Tomato"
    expect(page).to have_content("Tomato")
    expect(page).to have_content("Solanaceae")
  end

  it "shows Add new button" do
    visit plants_path
    expect(page).to have_link("Add new")
  end
end
