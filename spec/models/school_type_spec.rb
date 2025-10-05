require 'rails_helper'

RSpec.describe SchoolType, type: :model do
  describe 'associations' do
    it 'has many degrees through school_type_degrees' do
      school_type = create(:school_type)
      degree1 = create(:degree, abbreviation: 'Abitur')
      degree2 = create(:degree, abbreviation: 'MSA')
      
      school_type.degrees << degree1
      school_type.degrees << degree2
      
      expect(school_type.degrees).to include(degree1, degree2)
      expect(school_type.degrees.count).to eq(2)
    end
  end
end
