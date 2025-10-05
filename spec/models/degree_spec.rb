require 'rails_helper'

RSpec.describe Degree, type: :model do
  describe 'validations' do
    it 'requires an abbreviation' do
      degree = Degree.new(name: 'Test', description: 'Test')
      expect(degree).not_to be_valid
      expect(degree.errors[:abbreviation]).to include("can't be blank")
    end

    it 'requires a name' do
      degree = Degree.new(abbreviation: 'TEST', description: 'Test')
      expect(degree).not_to be_valid
      expect(degree.errors[:name]).to include("can't be blank")
    end

    it 'requires unique abbreviation' do
      create(:degree, abbreviation: 'Abitur')
      duplicate = Degree.new(abbreviation: 'Abitur', name: 'Test', description: 'Test')
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:abbreviation]).to include('has already been taken')
    end

    it 'is valid with all required attributes' do
      degree = Degree.new(
        abbreviation: 'MSA',
        name: 'Mittlerer Schulabschluss',
        description: 'Intermediate certificate'
      )
      expect(degree).to be_valid
    end
  end

  describe 'associations' do
    it 'has many school_types through school_type_degrees' do
      degree = create(:degree)
      school_type1 = create(:school_type)
      school_type2 = create(:school_type)
      
      degree.school_types << school_type1
      degree.school_types << school_type2
      
      expect(degree.school_types).to include(school_type1, school_type2)
      expect(degree.school_types.count).to eq(2)
    end
  end
end
