# frozen_string_literal: true

class Favorite < ApplicationRecord
  belongs_to :user
  belongs_to :pet

  validates :user_id, uniqueness: { scope: :pet_id }
  validate :user_must_be_an_adopter

  private

  def user_must_be_an_adopter
    return if user&.role == 'adopter'

    errors.add(:user, 'must be an adopter to favorite a pet')
  end
end
