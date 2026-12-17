# frozen_string_literal: true

require 'rails_helper'

RSpec.describe AdoptionApplicationsController, type: :controller do
  describe 'authentication and authorization callbacks' do
    let(:callbacks) do
      described_class._process_action_callbacks
                     .select { |callback| callback.kind == :before }
    end

    it 'requires authentication before accessing applications' do
      expect(callbacks.map(&:filter)).to include(:require_login)
    end

    it 'checks adopter permissions before creating applications' do
      callback = callbacks.find { |item| item.filter == :require_adopter }

      expect(callback).not_to be_nil
      expect(callback.instance_variable_get(:@if)).not_to be_empty
    end

    it 'loads an application before displaying its details' do
      expect(callbacks.map(&:filter)).to include(:set_adoption_application)
    end
  end
end
