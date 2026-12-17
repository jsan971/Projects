# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Favorites from the adopter dashboard', type: :system do
  fixtures :users

  let(:adopter) { users(:one) }

  before do
    driven_by(:rack_test)

    visit login_path
    fill_in 'Email', with: adopter.email
    fill_in 'Password', with: 'secret123'
    click_button 'Login'

    visit dashboard_path
  end

  it 'opens favorites page from dashboard' do
    click_link 'View favorite pets →'
    expect(page).to have_current_path(favorites_path)
    expect(page).to have_css('h1', text: 'Favorites')
  end

  it 'shows an empty state when there are no favorites' do
    click_link 'View favorite pets →'
    expect(page).to have_content("You haven't favorited any pets yet. Start browsing and add your favorites!")
    expect(page).to have_link('Browse Pets', href: pets_path)
  end
end
