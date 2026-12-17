# frozen_string_literal: true

class AdoptionApplication < ApplicationRecord
  STATUSES = [
    'Submitted',
    'Under Review',
    'Approved',
    'Denied',
    'Withdrawn'
  ].freeze

  belongs_to :user
  belongs_to :pet

  scope :for_shelter, lambda { |shelter_id|
    joins(:pet).where(pets: { shelter_id: shelter_id })
  }

  validates :status, :housing_type, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :household_description, presence: true
  validates :previous_pet_experience, presence: true, if: :requires_adoption_details?

  validate :pet_must_be_available, on: :create

  before_validation :set_default_status, on: :create
  before_validation :set_submitted_at, on: :create

  def set_under_review_status
    update!(status: 'Under Review') if status == 'Submitted'
  end

  private

  def set_default_status
    self.status = 'Submitted' if status.blank? || status == 'pending'
  end

  def set_submitted_at
    self.submitted_at ||= Time.current
  end

  def requires_adoption_details?
    user.nil? || user.role == 'adopter'
  end

  def pet_must_be_available
    return if pet.nil? || pet.adoption_status == Pet::AVAILABLE_STATUS

    errors.add(:pet, 'must be available for adoption')
  end
end
