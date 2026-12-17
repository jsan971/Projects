# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'adoption_applications/index.html.erb', type: :view do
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
      status: 'Submitted',
      housing_type: 'House',
      household_description: 'Test household',
      previous_pet_experience: 'Previously owned dogs'
    )
  end

  it 'shows the pet, status, and a link to view the application' do
    allow(view).to receive(:shelter_reviewer?).and_return(false)
    assign(:adoption_applications, [application])
    render

    expect(rendered).to include('Test Pet', 'Submitted')
    expect(rendered).to include(adoption_application_path(application))
  end

  it 'shows a message when there are no applications' do
    allow(view).to receive(:shelter_reviewer?).and_return(false)
    assign(:adoption_applications, [])
    render

    expect(rendered).to include('You have not submitted any adoption applications yet.')
  end
end
