# frozen_string_literal: true

require 'uri'

class Pet < ApplicationRecord
  AVAILABLE_STATUS = 'available'
  ADOPTION_STATUS = %w[available pending adopted].freeze

  belongs_to :shelter

  scope :available, -> { where(adoption_status: AVAILABLE_STATUS) }

  validates :name, :species, :adoption_status, presence: true
  validates :age, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :adoption_status, inclusion: { in: ADOPTION_STATUS }
  validate :image_url_must_be_http_url, if: -> { image_url.present? }

  has_many :favorites, dependent: :destroy
  has_many :favorited_by, through: :favorites, source: :user

  after_update_commit :notify_favorites_if_adoption_status_changed, if: :saved_change_to_adoption_status?

  private

  # def notify_favorites_if_adoption_status_changed
  #   return unless adoption_status == 'adopted'

  #   favorited_by.each do |user|
  #     UserMailer.pet_adopted_notification(user, self).deliver_later
  #   end
  # end

  def image_url_must_be_http_url
    uri = URI.parse(image_url)
    return if uri.is_a?(URI::HTTP) && uri.host.present?

    errors.add(:image_url, 'must be an HTTPS url')
  rescue URI::InvalidURIError
    errors.add(:image_url, 'must be an HTTPS url')
  end

  def notify_favorites_if_adoption_status_changed
    previous_status, new_status = previous_changes.fetch('adoption_status')

    favorites.includes(:user).find_each do |favorite|
      AdoptionStatusMailer.with(
        user: favorite.user,
        pet: self,
        previous_status: previous_status,
        new_status: new_status
      ).adoption_status_changed.deliver_later
    end
  end
end
