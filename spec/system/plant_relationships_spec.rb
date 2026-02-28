require "rails_helper"

RSpec.describe "Plant Relationships", type: :system do
  before do
    driven_by :selenium_firefox_headless
  end

  let!(:tomato) { create(:plant, name: "Tomato") }

  describe "companion planting" do
    it "adds a companion with an existing plant" do
      basil = create(:plant, name: "Basil")
      visit plant_path(tomato)

      within("details", text: "Companion Plants") do
        fill_in "companion_planting[companion_name]", with: "Bas"
        # Wait for autocomplete dropdown (300ms debounce + fetch)
        expect(page).to have_css(".autocomplete__option", text: "Basil", wait: 5)
        find(".autocomplete__option", text: "Basil").click

        select "Good", from: "companion_planting[relationship]"
        fill_in "companion_planting[notes]", with: "Repels pests"
        click_button "Add"
      end

      expect(page).to have_content("Companion added")
      within("details", text: "Companion Plants") do
        expect(page).to have_link("Basil", href: plant_path(basil))
        expect(page).to have_content("Repels pests")
      end

      # Verify it was resolved (has companion_plant_id)
      cp = CompanionPlanting.last
      expect(cp.companion_plant_id).to eq(basil.id)
    end

    it "adds a companion with a placeholder (plant not in database)" do
      visit plant_path(tomato)

      within("details", text: "Companion Plants") do
        fill_in "companion_planting[companion_name]", with: "Marigold"
        select "Good", from: "companion_planting[relationship]"
        click_button "Add"
      end

      expect(page).to have_content("Companion added")
      within("details", text: "Companion Plants") do
        expect(page).to have_content("Marigold")
        expect(page).to have_content("Not in database")
        expect(page).not_to have_link("Marigold")
      end

      # Verify it's unresolved
      cp = CompanionPlanting.last
      expect(cp.companion_plant_id).to be_nil
    end

    it "removes a companion" do
      create(:companion_planting, plant: tomato, companion_name: "Basil", relationship: :good)
      visit plant_path(tomato)

      within("details", text: "Companion Plants") do
        accept_confirm("Remove this companion?") do
          click_link "Remove"
        end
      end

      expect(page).to have_content("Companion removed")
      expect(CompanionPlanting.count).to eq(0)
    end
  end

  describe "succession planting" do
    it "adds a successor with an existing plant" do
      lettuce = create(:plant, name: "Lettuce")
      visit plant_path(tomato)

      # Succession section is collapsed by default, click to expand
      find("summary", text: "Succession Planting").click

      within("details", text: "Succession Planting") do
        fill_in "succession_planting[successor_name]", with: "Let"
        # Wait for autocomplete dropdown (300ms debounce + fetch)
        expect(page).to have_css(".autocomplete__option", text: "Lettuce", wait: 5)
        find(".autocomplete__option", text: "Lettuce").click

        click_button "Add"
      end

      expect(page).to have_content("Successor added")
      # After redirect the section may be collapsed again, expand it
      find("summary", text: "Succession Planting").click

      within("details", text: "Succession Planting") do
        expect(page).to have_link("Lettuce", href: plant_path(lettuce))
      end
    end

    it "adds a successor with a placeholder" do
      visit plant_path(tomato)

      # Succession section is collapsed by default, click to expand
      find("summary", text: "Succession Planting").click

      within("details", text: "Succession Planting") do
        fill_in "succession_planting[successor_name]", with: "Radish"
        click_button "Add"
      end

      expect(page).to have_content("Successor added")
      # After redirect the section may be collapsed again, expand it
      find("summary", text: "Succession Planting").click

      within("details", text: "Succession Planting") do
        expect(page).to have_content("Radish")
        expect(page).to have_content("Not in database")
      end
    end
  end
end
