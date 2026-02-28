require "rails_helper"

RSpec.describe VarietyName, type: :model do
  describe "validations" do
    it "requires variety" do
      name = VarietyName.new(language: :en, name: "Roma")
      expect(name).not_to be_valid
      expect(name.errors[:variety]).to be_present
    end

    it "requires language" do
      variety = create(:variety)
      name = VarietyName.new(variety: variety, name: "Roma")
      expect(name).not_to be_valid
      expect(name.errors[:language]).to be_present
    end

    it "requires name" do
      variety = create(:variety)
      name = VarietyName.new(variety: variety, language: :en)
      expect(name).not_to be_valid
      expect(name.errors[:name]).to be_present
    end

    it "enforces uniqueness of name scoped to variety and language" do
      variety = create(:variety)
      create(:variety_name, variety: variety, language: :en, name: "Roma")

      duplicate = VarietyName.new(variety: variety, language: :en, name: "Roma")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end
  end

  describe "Nameable concern" do
    it "auto-sets is_primary on the first name for a language" do
      variety = create(:variety)
      name = variety.names.create!(language: :en, name: "Roma")

      expect(name.is_primary).to be true
    end

    it "does not override existing primary" do
      variety = create(:variety)
      first_name = variety.names.create!(language: :en, name: "Roma")
      second_name = variety.names.create!(language: :en, name: "Roma VF")

      expect(first_name.reload.is_primary).to be true
      expect(second_name.reload.is_primary).to be false
    end

    it "sets primary independently per language" do
      variety = create(:variety)
      en_name = variety.names.create!(language: :en, name: "Roma")
      pt_name = variety.names.create!(language: :pt, name: "Roma PT")

      expect(en_name.is_primary).to be true
      expect(pt_name.is_primary).to be true
    end
  end
end
