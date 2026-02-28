require "rails_helper"

RSpec.describe "Smart Create", type: :system do
  before do
    driven_by :selenium_firefox_headless
  end

  let!(:family) { create(:plant_family, name: "Solanaceae", name_language: :la) }
  let!(:tomato) { create(:plant, plant_family: family, name: "Tomato", name_language: :en) }

  it "navigates to Add variety from search results" do
    visit new_plant_path

    fill_in type: "search", with: "Tomato"
    expect(page).to have_link("Add variety")

    click_link "Add variety"

    expect(page).to have_content("Add variety of Tomato")
    expect(page).to have_field("variety[name]")
  end

  it "pre-fills variety name from search query remainder" do
    visit new_plant_path

    fill_in type: "search", with: "Tomato San Marzano"
    expect(page).to have_link("Add variety")

    click_link "Add variety"

    expect(page).to have_content("Add variety of Tomato")
    expect(page).to have_field("variety[name]", with: "San Marzano")
  end

  it "navigates to View plant from search results" do
    visit new_plant_path

    fill_in type: "search", with: "Tomato"
    expect(page).to have_link("View")

    click_link "View"

    expect(page).to have_content("Tomato")
    expect(page).to have_current_path(plant_path(tomato))
  end

  it "navigates to Create new plant from search results" do
    visit new_plant_path

    fill_in type: "search", with: "Zucchini"
    expect(page).to have_content("Create new")

    click_link "Create new plant"

    expect(page).to have_content("Add to Plant Database")
    expect(page).to have_field("plant[name]")
  end
end
