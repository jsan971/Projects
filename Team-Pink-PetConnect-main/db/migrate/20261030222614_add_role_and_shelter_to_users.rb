# frozen_string_literal: true

class AddRoleAndShelterToUsers < ActiveRecord::Migration[8.1]
  # def change
  #   add_column :users, :role, :string, null: false, default: 'adopter'
  #   add_reference :users, :shelter, null: true, foreign_key: true
  # end
  def up
    add_column :users, :role, :string, null: false, default: 'adopter' unless column_exists?(:users, :role)

    add_reference :users, :shelter, null: true, foreign_key: true unless column_exists?(:users, :shelter_id)

    add_index :users, :shelter_id unless index_exists?(:users, :shelter_id)
    add_foreign_key :users, :shelters unless foreign_key_exists?(:users, :shelters)
  end

  def down
    raise ActiveRecord::IrreversibleMigration,
          'This migration already fixed pre existing columns'
  end
end
