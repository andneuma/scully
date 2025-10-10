require 'rails_helper'

RSpec.describe SchoolDegree, type: :model do
  describe 'associations' do
    it { should belong_to(:school) }
    it { should belong_to(:degree) }
  end

  describe 'validations' do
    let!(:school) { create(:school) }
    let!(:degree) { create(:degree) }
    subject { build(:school_degree, school: school, degree: degree) }
    
    it { should validate_uniqueness_of(:school_id).scoped_to(:degree_id) }
  end

  describe 'factory' do
    it 'should create valid school degree' do
      school_degree = create(:school_degree)
      expect(school_degree).to be_valid
      expect(school_degree.school).to be_present
      expect(school_degree.degree).to be_present
    end
  end

  describe 'uniqueness constraint' do
    let!(:school) { create(:school) }
    let!(:degree) { create(:degree) }

    it 'should prevent duplicate school-degree associations' do
      SchoolDegree.create!(school: school, degree: degree)
      
      expect {
        SchoolDegree.create!(school: school, degree: degree)
      }.to raise_error(ActiveRecord::RecordInvalid, /School has already been taken/)
    end
  end
end
