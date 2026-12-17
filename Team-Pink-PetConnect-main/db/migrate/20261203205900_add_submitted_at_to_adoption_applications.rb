# frozen_string_literal: true

class AddSubmittedAtToAdoptionApplications < ActiveRecord::Migration[8.1]
  def change
    add_column :adoption_applications, :submitted_at, :datetime unless column_exists?(:adoption_applications, :submitted_at)
  end
end
