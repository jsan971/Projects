# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AdoptionApplication, type: :model do
  describe 'default values' do
    it 'sets the status to Submitted for a new application' do
      application = described_class.new

      application.send(:set_default_status)

      expect(application.status).to eq('Submitted')
    end

    it 'sets the submission timestamp for a new application' do
      application = described_class.new

      application.send(:set_submitted_at)

      expect(application.submitted_at).not_to be_nil
    end

    it 'preserves an explicitly provided submission timestamp' do
      timestamp = 1.day.ago
      application = described_class.new(submitted_at: timestamp)

      application.send(:set_submitted_at)

      expect(application.submitted_at).to be_within(0.000001).of(timestamp)
    end
  end

  describe 'validations' do
    it 'rejects an invalid application status' do
      application = described_class.new(status: 'Random Status')

      expect(application).not_to be_valid
      expect(application.errors[:status]).to be_present
    end

    it 'requires a housing type' do
      application = described_class.new(housing_type: nil)

      application.valid?

      expect(application.errors[:housing_type]).to be_present
    end

    it 'requires a household description' do
      application = described_class.new(household_description: nil)

      application.valid?

      expect(application.errors[:household_description]).to be_present
    end

    it 'requires previous pet experience' do
      application = described_class.new(previous_pet_experience: nil)

      application.valid?

      expect(application.errors[:previous_pet_experience]).to be_present
    end

    it 'accepts all supported application statuses' do
      expect(described_class::STATUSES).to contain_exactly(
        'Submitted',
        'Under Review',
        'Approved',
        'Denied',
        'Withdrawn'
      )
    end
  end

  describe 'pet availability' do
    let(:application) { described_class.new }

    before do
      allow(application).to receive(:pet).and_return(pet)
    end

    context 'when the pet is available' do
      let(:pet) { Struct.new(:adoption_status).new('available') }

      it 'does not add an availability error' do
        application.send(:pet_must_be_available)

        expect(application.errors[:pet]).to be_empty
      end
    end

    context 'when the pet is pending' do
      let(:pet) { Struct.new(:adoption_status).new('pending') }

      it 'rejects the application' do
        application.send(:pet_must_be_available)

        expect(application.errors[:pet]).to include(
          'must be available for adoption'
        )
      end
    end

    context 'when the pet is adopted' do
      let(:pet) { Struct.new(:adoption_status).new('adopted') }

      it 'rejects the application' do
        application.send(:pet_must_be_available)

        expect(application.errors[:pet]).to include(
          'must be available for adoption'
        )
      end
    end
  end
end
