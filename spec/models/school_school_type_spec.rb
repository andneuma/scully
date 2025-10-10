require 'rails_helper'

RSpec.describe SchoolSchoolType, type: :model do
  describe 'associations' do
    it { should belong_to(:school) }
    it { should belong_to(:school_type) }
  end

  describe 'validations' do
    let!(:school) { create(:school) }
    let!(:school_type) { create(:school_type) }
    subject { build(:school_school_type, school: school, school_type: school_type) }
    
    it { should validate_uniqueness_of(:school_id).scoped_to(:school_type_id) }
  end

  describe 'factory' do
    it 'creates a valid school_school_type' do
      school_school_type = create(:school_school_type)
      expect(school_school_type).to be_valid
      expect(school_school_type.school).to be_present
      expect(school_school_type.school_type).to be_present
    end
  end

  describe 'preventing duplicates' do
    let(:school) { create(:school) }
    let(:school_type) { create(:school_type) }

    it 'allows the same school to have different school types' do
      school_type_2 = create(:school_type, name: 'Another Type', text: 'Another')
      
      create(:school_school_type, school: school, school_type: school_type)
      school_school_type_2 = build(:school_school_type, school: school, school_type: school_type_2)
      
      expect(school_school_type_2).to be_valid
    end

    it 'prevents duplicate school_id and school_type_id combinations' do
      create(:school_school_type, school: school, school_type: school_type)
      duplicate = build(:school_school_type, school: school, school_type: school_type)
      
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:school_id]).to include('has already been taken')
    end
  end
end

