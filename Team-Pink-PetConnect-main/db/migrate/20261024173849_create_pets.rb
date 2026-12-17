# frozen_string_literal: true

class CreatePets < ActiveRecord::Migration[8.1]
  def change
    create_table :pets, if_not_exists: true do |t|
      t.references :shelter, null: false, foreign_key: true
      t.string :name, null: false
      t.string :species, null: false
      t.string :breed, null: false
      t.integer :age, null: false
      t.string :sex, null: false
      t.string :size, null: false
      t.text :description, null: false
      t.string :adoption_status, null: false
      t.string :image_url

      t.timestamps
    end

    add_index :pets, :adoption_status, if_not_exists: true
  end
end
