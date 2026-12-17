# frozen_string_literal: true

class CreateUsers < ActiveRecord::Migration[8.1]
  def change
    create_table :users, if_not_exists: true do |t|
      t.bigint :shelter_id
      t.string :name, null: false
      t.string :email, null: false
      t.string :password_digest, null: false
      t.string :role, null: false, default: 'adopter'

      t.timestamps
    end

    add_index :users, :email, unique: true, if_not_exists: true
    add_index :users, :shelter_id, if_not_exists: true
  end
end
