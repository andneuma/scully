require 'rails_helper'

RSpec.describe SchoolType, type: :model do
  describe 'associations' do
    it { should have_many(:school_school_types).dependent(:destroy) }
    it { should have_many(:schools).through(:school_school_types) }

    it 'has many degrees through school_type_degrees' do
      school_type = create(:school_type)
      degree1 = create(:degree, abbreviation: 'Abitur')
      degree2 = create(:degree, abbreviation: 'MSA')
      
      school_type.degrees << degree1
      school_type.degrees << degree2
      
      expect(school_type.degrees).to include(degree1, degree2)
      expect(school_type.degrees.count).to eq(2)
    end

    it 'can have multiple schools' do
      school_type = create(:school_type)
      school1 = create(:school)
      school2 = create(:school)
      
      school_type.schools << [school1, school2]
      
      expect(school_type.schools).to include(school1, school2)
      expect(school_type.schools.count).to eq(2)
    end
  end
end
