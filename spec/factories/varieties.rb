FactoryBot.define do
  factory :variety do
    plant

    transient do
      name { nil }
      name_language { :en }
    end

    after(:create) do |variety, evaluator|
      if evaluator.name
        variety.names.create!(language: evaluator.name_language, name: evaluator.name)
      end
    end
  end
end
