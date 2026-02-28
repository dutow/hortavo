class VarietyName < ApplicationRecord
  include Nameable

  belongs_to :variety

  validates :language, presence: true
  validates :name, presence: true
  validates :name, uniqueness: { scope: [:variety_id, :language] }
end
