# frozen_string_literal: true

class ChangeAdoptionApplicationStatusDefault < ActiveRecord::Migration[8.1]
  def change
    change_column_default :adoption_applications, :status, from: 'pending', to: 'Submitted'
  end
end
