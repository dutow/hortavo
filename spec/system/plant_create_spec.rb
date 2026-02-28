require "rails_helper"

RSpec.describe "Plant Create", type: :system do
  before do
    driven_by :selenium_firefox_headless
  end

  it "creates a new plant with a new family" do
    # The smart create flow requires a name param to show the form
    visit new_plant_path(name: "Basil")

    # Name field should be pre-filled from the URL param
    expect(page).to have_field("plant[name]")

    # Create new family
    fill_in "plant[family_name]", with: "Lamiaceae"

    # Submit
    click_button "Create Plant"

    expect(page).to have_content("Plant created")
    expect(page).to have_content("Basil")
  end

  it "creates a variety from an existing plant" do
    plant = create(:plant, name: "Tomato", name_language: :en)
    visit new_plant_variety_path(plant)

    fill_in "variety[name]", with: "Roma"
    click_button "Create Variety"

    expect(page).to have_content("Variety created")
    expect(page).to have_content("Roma")
  end
end
