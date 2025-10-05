require 'rails_helper'

RSpec.describe SchoolTypeDegree, type: :model do
  describe 'associations' do
    it 'belongs to school_type' do
      association = SchoolTypeDegree.reflect_on_association(:school_type)
      expect(association.macro).to eq(:belongs_to)
    end

    it 'belongs to degree' do
      association = SchoolTypeDegree.reflect_on_association(:degree)
      expect(association.macro).to eq(:belongs_to)
    end
  end

  describe 'validations' do
    it 'prevents duplicate school_type and degree combinations' do
      school_type = create(:school_type)
      degree = create(:degree)
      
      SchoolTypeDegree.create!(school_type: school_type, degree: degree)
      duplicate = SchoolTypeDegree.new(school_type: school_type, degree: degree)
      
      expect(duplicate).not_to be_valid
    end
  end
end
