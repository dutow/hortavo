require "rails_helper"

RSpec.describe "LLM Variety Creation", type: :system do
  let(:creator) { instance_double(VarietyCreator) }

  before do
    allow(VarietyCreator).to receive(:new).and_return(creator)
    driven_by :selenium_firefox_headless
  end

  it "creates a variety via AI and lands on the show page" do
    family = create(:plant_family, name: "Cucurbitaceae")
    plant = create(:plant, plant_family: family, name: "Cucumber")
    variety = create(:variety, plant: plant, name: "Black Beauty")

    allow(creator).to receive(:create).and_return({
      family: family, plant: plant, variety: variety
    })

    visit plants_path
    click_link "Add with AI"

    expect(page).to have_content("Add variety with AI")

    fill_in "Plant and variety name", with: "Cucumber Black Beauty"
    click_button "Create with AI"

    expect(page).to have_current_path(plant_variety_path(plant, variety))
    expect(page).to have_content("created with AI-populated data")
  end

  it "shows a friendly message when rate limited" do
    allow(creator).to receive(:create).and_raise(RubyLLM::RateLimitError)

    visit new_llm_variety_path
    fill_in "Plant and variety name", with: "Tomato San Marzano"
    click_button "Create with AI"

    expect(page).to have_current_path(new_llm_variety_path)
    expect(page).to have_content("rate limit exceeded")
  end

  it "shows error for unrecognized input" do
    allow(creator).to receive(:create).and_return({
      error: "LLM could not identify 'Xyzzy Florb' as a real plant or variety."
    })

    visit new_llm_variety_path
    fill_in "Plant and variety name", with: "Xyzzy Florb"
    click_button "Create with AI"

    expect(page).to have_current_path(new_llm_variety_path)
    expect(page).to have_content("could not identify")
  end
end
