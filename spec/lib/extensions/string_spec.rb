require 'rails_helper'

RSpec.describe String do
  describe '#is_email?' do
    it 'returns true for valid email addresses' do
      expect('user@example.com').to be_is_email
      expect('test.email@domain.co.uk').to be_is_email
      expect('user+tag@example.org').to be_is_email
      expect('user123@subdomain.example.com').to be_is_email
    end

    it 'returns false for invalid email addresses' do
      expect('invalid-email').not_to be_is_email
      expect('user@').not_to be_is_email
      expect('@example.com').not_to be_is_email
      expect('user@.com').not_to be_is_email
      expect('user@example.').not_to be_is_email
      expect('').not_to be_is_email
      expect('user name@example.com').not_to be_is_email
    end

    it 'is case insensitive' do
      expect('USER@EXAMPLE.COM').to be_is_email
      expect('User@Example.Com').to be_is_email
    end
  end
end

