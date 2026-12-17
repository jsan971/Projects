# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'dashboards/show.html.erb', type: :view do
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
  let(:status) { 'Submitted' }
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

  it 'shows the dashboard sections and pending application' do
    assign_dashboard(pending: [application])
    render

    expect(rendered).to include(
      'Recent Adoption Applications',
      'Pending Adoption Applications',
      'Under Review Applications',
      'Accepted Applications',
      'Rejected Applications',
      'Test Applicant',
      'Test Pet',
      'Submitted'
    )
  end

  context 'when an application is under review' do
    let(:status) { 'Under Review' }

    it 'shows links and actions to review the application' do
      assign_dashboard(under_review: [application])
      render

      expect(rendered).to include('View', 'Accept', 'Reject')
      expect(rendered).to include(adoption_application_path(application))
      expect(rendered).to include(update_status_adoption_application_path(application))
    end
  end

  it 'shows an empty-state message when there are no applications' do
    assign_dashboard
    render

    expect(rendered).to include('No applications found')
  end

  def assign_dashboard(pending: [], under_review: [], accepted: [], rejected: [])
    assign(:pending_applications, pending)
    assign(:under_review_applications, under_review)
    assign(:accepted_applications, accepted)
    assign(:rejected_applications, rejected)
    assign(:recent_applications, pending + under_review + accepted + rejected)
  end
end
