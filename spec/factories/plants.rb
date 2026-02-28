FactoryBot.define do
  factory :plant do
    plant_family

    transient do
      name { nil }
      name_language { :en }
    end

    after(:create) do |plant, evaluator|
      if evaluator.name
        plant.names.create!(language: evaluator.name_language, name: evaluator.name)
      end
    end
  end
end
