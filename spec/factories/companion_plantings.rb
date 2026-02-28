FactoryBot.define do
  factory :companion_planting do
    plant
    companion_name { "Basil" }
    relationship { :good }
  end
end
