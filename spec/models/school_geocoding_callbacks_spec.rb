require 'rails_helper'

RSpec.describe School, 'geocoding callbacks' do
  let(:school) { School.new(name: 'Test School', school_website: 'https://example.com', address: 'Test Address') }
  
  describe 'after_save callback' do
    it 'calls geocode_address when address changes' do
      school.save!
      allow(school).to receive(:geocode_address)
      
      school.address = 'New Address'
      school.save!
      
      expect(school).to have_received(:geocode_address)
    end
    
    it 'does not call geocode_address when address does not change' do
      school.save!
      allow(school).to receive(:geocode_address)
      
      school.name = 'New Name'
      school.save!
      
      expect(school).not_to have_received(:geocode_address)
    end
    
    it 'does not call geocode_address when only contact info changes' do
      school.save!
      allow(school).to receive(:geocode_address)
      
      school.email = 'new@email.com'
      school.telephone = '+49 30 123456'
      school.save!
      
      expect(school).not_to have_received(:geocode_address)
    end
  end
  
  describe 'after_create callback' do
    it 'calls geocode_address when creating a new school with address' do
      allow(school).to receive(:geocode_address)
      
      school.save!
      
      expect(school).to have_received(:geocode_address)
    end
    
    it 'does not call geocode_address when creating a school without address' do
      school_without_address = School.new(name: 'Test School', school_website: 'https://example.com', address: nil)
      allow(school_without_address).to receive(:geocode_address)
      
      school_without_address.save!(validate: false)
      
      expect(school_without_address).not_to have_received(:geocode_address)
    end
  end
end
