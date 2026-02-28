module Nameable
  extend ActiveSupport::Concern

  included do
    before_validation :auto_set_primary, on: :create
  end

  private

  def auto_set_primary
    return if is_primary

    # Find the parent association (e.g., :plant_family, :plant, :variety)
    parent_assoc = self.class.reflect_on_all_associations(:belongs_to).first
    return unless parent_assoc

    parent_record = send(parent_assoc.name)
    return unless parent_record

    existing_primary = parent_record.names.where(language: language, is_primary: true).exists?
    self.is_primary = true unless existing_primary
  end
end
