require 'rails_helper'

RSpec.describe DemandStatistic, type: :model do
  include ActiveSupport::Testing::TimeHelpers
  describe 'associations' do
    it { should belong_to(:school) }
  end

  describe 'validations' do
    subject { build(:demand_statistic) }

    it { should validate_presence_of(:school_id) }
    it { should validate_presence_of(:school_year) }
    
    describe 'school_year format' do
      let(:school) { create(:school) }

      it 'accepts valid format YYYY/YY' do
        statistic = build(:demand_statistic, school: school, school_year: '2025/26')
        expect(statistic).to be_valid
      end

      it 'rejects invalid format without slash' do
        statistic = build(:demand_statistic, school: school, school_year: '202526')
        expect(statistic).not_to be_valid
        expect(statistic.errors[:school_year]).to include('must be in format YYYY/YY')
      end

      it 'rejects invalid format with wrong year length' do
        statistic = build(:demand_statistic, school: school, school_year: '25/26')
        expect(statistic).not_to be_valid
      end

      it 'rejects invalid format with 4-digit second year' do
        statistic = build(:demand_statistic, school: school, school_year: '2025/2026')
        expect(statistic).not_to be_valid
      end
    end

    describe 'available_spots validation' do
      let(:school) { create(:school) }

      it { should validate_numericality_of(:available_spots).only_integer.is_greater_than_or_equal_to(0).allow_nil }

      it 'accepts nil' do
        statistic = build(:demand_statistic, school: school, available_spots: nil)
        expect(statistic).to be_valid
      end

      it 'accepts zero' do
        statistic = build(:demand_statistic, school: school, available_spots: 0)
        expect(statistic).to be_valid
      end

      it 'accepts positive integers' do
        statistic = build(:demand_statistic, school: school, available_spots: 130)
        expect(statistic).to be_valid
      end

      it 'rejects negative numbers' do
        statistic = build(:demand_statistic, school: school, available_spots: -10)
        expect(statistic).not_to be_valid
      end

      it 'rejects floats' do
        statistic = build(:demand_statistic, school: school, available_spots: 130.5)
        expect(statistic).not_to be_valid
      end
    end

    describe 'first_choices validation' do
      let(:school) { create(:school) }

      it { should validate_numericality_of(:first_choices).only_integer.is_greater_than_or_equal_to(0).allow_nil }

      it 'accepts nil' do
        statistic = build(:demand_statistic, school: school, first_choices: nil)
        expect(statistic).to be_valid
      end

      it 'accepts zero' do
        statistic = build(:demand_statistic, school: school, first_choices: 0)
        expect(statistic).to be_valid
      end

      it 'accepts positive integers' do
        statistic = build(:demand_statistic, school: school, first_choices: 449)
        expect(statistic).to be_valid
      end

      it 'rejects negative numbers' do
        statistic = build(:demand_statistic, school: school, first_choices: -10)
        expect(statistic).not_to be_valid
      end
    end

    describe 'uniqueness validation' do
      it 'validates uniqueness of school_id scoped to school_year' do
        school = create(:school)
        create(:demand_statistic, school: school, school_year: '2025/26')
        
        duplicate = build(:demand_statistic, school: school, school_year: '2025/26')
        expect(duplicate).not_to be_valid
        expect(duplicate.errors[:school_id]).to include('has already been taken')
      end

      it 'allows same school with different school_year' do
        school = create(:school)
        create(:demand_statistic, school: school, school_year: '2025/26')
        
        different_year = build(:demand_statistic, school: school, school_year: '2024/25')
        expect(different_year).to be_valid
      end

      it 'allows different schools with same school_year' do
        school1 = create(:school)
        school2 = create(:school)
        create(:demand_statistic, school: school1, school_year: '2025/26')
        
        different_school = build(:demand_statistic, school: school2, school_year: '2025/26')
        expect(different_school).to be_valid
      end
    end
  end

  describe '#demand_ratio' do
    it 'calculates percentage correctly' do
      statistic = build(:demand_statistic, available_spots: 130, first_choices: 449)
      expect(statistic.demand_ratio).to eq(345)
    end

    it 'rounds to nearest integer' do
      statistic = build(:demand_statistic, available_spots: 100, first_choices: 123)
      expect(statistic.demand_ratio).to eq(123)
    end

    it 'handles demand less than supply' do
      statistic = build(:demand_statistic, available_spots: 200, first_choices: 100)
      expect(statistic.demand_ratio).to eq(50)
    end

    it 'returns nil when available_spots is nil' do
      statistic = build(:demand_statistic, available_spots: nil, first_choices: 100)
      expect(statistic.demand_ratio).to be_nil
    end

    it 'returns nil when first_choices is nil' do
      statistic = build(:demand_statistic, available_spots: 100, first_choices: nil)
      expect(statistic.demand_ratio).to be_nil
    end

    it 'returns nil when available_spots is zero' do
      statistic = build(:demand_statistic, available_spots: 0, first_choices: 100)
      expect(statistic.demand_ratio).to be_nil
    end

    it 'returns 0 when first_choices is zero' do
      statistic = build(:demand_statistic, available_spots: 100, first_choices: 0)
      expect(statistic.demand_ratio).to eq(0)
    end
  end

  describe '#oversubscribed?' do
    it 'returns true when demand exceeds supply' do
      statistic = build(:demand_statistic, available_spots: 100, first_choices: 200)
      expect(statistic.oversubscribed?).to be true
    end

    it 'returns false when supply meets demand' do
      statistic = build(:demand_statistic, available_spots: 100, first_choices: 100)
      expect(statistic.oversubscribed?).to be false
    end

    it 'returns false when supply exceeds demand' do
      statistic = build(:demand_statistic, available_spots: 200, first_choices: 100)
      expect(statistic.oversubscribed?).to be false
    end

    it 'returns nil when demand_ratio is nil' do
      statistic = build(:demand_statistic, available_spots: nil, first_choices: 100)
      expect(statistic.oversubscribed?).to be_nil
    end
  end

  describe 'scopes' do
    let!(:school1) { create(:school) }
    let!(:school2) { create(:school) }
    let!(:stat_2025) { create(:demand_statistic, school: school1, school_year: '2025/26', available_spots: 100, first_choices: 200) }
    let!(:stat_2024) { create(:demand_statistic, school: school1, school_year: '2024/25', available_spots: 100, first_choices: 80) }
    let!(:stat_2025_school2) { create(:demand_statistic, school: school2, school_year: '2025/26', available_spots: 150, first_choices: 100) }

    describe '.for_year' do
      it 'returns statistics for specific year' do
        results = DemandStatistic.for_year('2025/26')
        expect(results).to include(stat_2025, stat_2025_school2)
        expect(results).not_to include(stat_2024)
      end

      it 'returns empty when no statistics for year' do
        results = DemandStatistic.for_year('2023/24')
        expect(results).to be_empty
      end
    end

    describe '.recent' do
      it 'returns statistics for current school year' do
        allow(DemandStatistic).to receive(:current_school_year).and_return('2025/26')
        
        results = DemandStatistic.recent
        expect(results).to include(stat_2025, stat_2025_school2)
        expect(results).not_to include(stat_2024)
      end
    end

    describe '.oversubscribed' do
      it 'returns only oversubscribed schools' do
        results = DemandStatistic.oversubscribed
        expect(results).to include(stat_2025)
        expect(results).not_to include(stat_2024, stat_2025_school2)
      end
    end
  end

  describe '.current_school_year' do
    it 'returns current year when after August' do
      travel_to Date.new(2025, 9, 1) do
        expect(DemandStatistic.current_school_year).to eq('2025/26')
      end
    end

    it 'returns previous year when before August' do
      travel_to Date.new(2025, 7, 1) do
        expect(DemandStatistic.current_school_year).to eq('2024/25')
      end
    end

    it 'returns current year when in August' do
      travel_to Date.new(2025, 8, 1) do
        expect(DemandStatistic.current_school_year).to eq('2025/26')
      end
    end

    it 'handles year transition correctly' do
      travel_to Date.new(2026, 1, 15) do
        expect(DemandStatistic.current_school_year).to eq('2025/26')
      end
    end
  end

  describe 'School association' do
    let(:school) { create(:school) }

    it 'is destroyed when school is destroyed' do
      statistic = create(:demand_statistic, school: school)
      expect { school.destroy }.to change { DemandStatistic.count }.by(-1)
    end
  end
end
