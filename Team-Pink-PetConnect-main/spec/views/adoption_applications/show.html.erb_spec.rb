# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'adoption_applications/show.html.erb', type: :view do
  let(:shelter) { Shelter.create!(name: 'Test Shelter') }
  let(:applicant) do
    User.create!(
      shelter_id: shelter.id,
      name: 'Test Applicant',
      email: 'applicant@test.com',
      password: 'password123',
      role: 'adopter'
    )
  end
  let(:pet) do
    Pet.create!(
      shelter: shelter,
      name: 'Test Pet',
      species: 'Dog',
      breed: 'Labrador',
      age: 2,
      sex: 'Male',
      size: 'Medium',
      description: 'A friendly test pet',
      adoption_status: 'available'
    )
  end
  let(:application) do
    AdoptionApplication.create!(
      user: applicant,
      pet: pet,
      status: status,
      housing_type: 'House',
      household_description: 'Test household',
      previous_pet_experience: 'Previously owned dogs'
    )
  end
  let(:status) { 'Submitted' }

  before do
    assign(:adoption_application, application)
    render
  end

  it 'shows the application details' do
    expect(rendered).to include('Test Pet', 'Submitted', 'House')
    expect(rendered).not_to include('Accept Application', 'Reject Application')
  end

  context 'when the application is under review' do
    let(:status) { 'Under Review' }

    it 'shows the current status to the adopter' do
      expect(rendered).to include('Under Review')
      expect(rendered).not_to include('Approve Application', 'Deny Application')
    end
  end
end
