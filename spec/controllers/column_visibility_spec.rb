require 'rails_helper'

RSpec.describe SchoolsController, type: :controller do
  let!(:school_type) { create(:school_type, name: 'Gymnasium') }
  let!(:school1) { create(:school, name: 'School A', district: 'Mitte', federal: true, students_count: 100, teachers_count: 10) }
  let!(:school2) { create(:school, name: 'School B', district: 'Charlottenburg', federal: false, students_count: 200, teachers_count: 20) }
  
  before do
    school1.school_types << school_type
    school2.school_types << school_type
  end

  describe "sorting with all columns" do
    it "supports sorting by federal column" do
      get :index, params: { sort: 'federal_asc' }
      expect(assigns(:schools)).to eq([school2, school1]) # false comes before true
    end

    it "supports sorting by students column" do
      get :index, params: { sort: 'students_asc' }
      expect(assigns(:schools)).to eq([school1, school2])
    end

    it "supports sorting by teachers column" do
      get :index, params: { sort: 'teachers_asc' }
      expect(assigns(:schools)).to eq([school1, school2])
    end

    it "supports sorting by demand column" do
      get :index, params: { sort: 'demand_asc' }
      expect(response).to be_successful
      # Demand sorting should work without breaking the count
      expect(assigns(:schools).count).to be_a(Integer)
    end

    it "supports sorting by demand column descending" do
      get :index, params: { sort: 'demand_desc' }
      expect(response).to be_successful
      # Demand sorting should work without breaking the count
      expect(assigns(:schools).count).to be_a(Integer)
    end
  end
end
