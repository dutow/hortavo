FactoryBot.define do
  factory :plant_family do
    transient do
      name { nil }
      name_language { :en }
    end

    after(:create) do |family, evaluator|
      if evaluator.name
        family.names.create!(language: evaluator.name_language, name: evaluator.name)
      end
    end
  end
end
