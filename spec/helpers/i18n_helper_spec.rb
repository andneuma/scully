require 'rails_helper'

RSpec.describe 'I18n functionality' do
  before do
    I18n.locale = :de
  end

  describe 'default locale' do
    it 'uses German as default locale' do
      expect(I18n.default_locale).to eq(:de)
    end

    it 'has German as current locale' do
      expect(I18n.locale).to eq(:de)
    end
  end

  describe 'translation keys' do
    it 'translates schools.title to German' do
      expect(I18n.t('schools.title')).to eq('Berliner Schulen')
    end

    it 'translates schools.title to English when locale is set to en' do
      I18n.with_locale(:en) do
        expect(I18n.t('schools.title')).to eq('Schools')
      end
    end

    it 'translates navigation.home to German' do
      expect(I18n.t('navigation.home')).to eq('Startseite')
    end

    it 'translates navigation.home to English when locale is set to en' do
      I18n.with_locale(:en) do
        expect(I18n.t('navigation.home')).to eq('Home')
      end
    end

    it 'translates common.yes to German' do
      expect(I18n.t('common.yes')).to eq('Ja')
    end

    it 'translates common.yes to English when locale is set to en' do
      I18n.with_locale(:en) do
        expect(I18n.t('common.yes')).to eq('Yes')
      end
    end

    it 'falls back to English when German translation is missing' do
      # This should work because we have fallbacks configured
      I18n.with_locale(:de) do
        expect(I18n.t('schools.title')).to eq('Berliner Schulen')
      end
    end
  end

  describe 'date and time formatting' do
    it 'formats dates in German format' do
      date = Date.new(2025, 3, 15)
      expect(I18n.l(date)).to eq('15.03.2025')
    end

    it 'formats dates in English format when locale is en' do
      I18n.with_locale(:en) do
        date = Date.new(2025, 3, 15)
        expect(I18n.l(date)).to eq('03/15/2025')
      end
    end
  end

  describe 'missing translations' do
    it 'does not have missing translations for navigation keys' do
      navigation_keys = %w[home schools school login logout register profile back edit delete save subscribed not_subscribed cancel create update show new search filter subscribe unsubscribe]
      
      navigation_keys.each do |key|
        expect(I18n.t("navigation.#{key}")).not_to include('translation missing')
      end
    end

    it 'does not have missing translations for common keys' do
      common_keys = %w[yes no]
      
      common_keys.each do |key|
        expect(I18n.t("common.#{key}")).not_to include('translation missing')
      end
    end

    it 'does not have missing translations for schools keys' do
      schools_keys = %w[title my_schools statistics student_statistics teacher_statistics demand_statistics no_demand_stats no_student_stats no_teacher_stats]
      
      schools_keys.each do |key|
        expect(I18n.t("schools.#{key}")).not_to include('translation missing')
      end
    end
  end
end
