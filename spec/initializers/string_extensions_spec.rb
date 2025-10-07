require 'rails_helper'

RSpec.describe String do
  describe '#valid_url?' do
    context 'with valid HTTPS URLs' do
    it 'returns false for http URLs' do
      expect('http://example.com'.valid_url?).to be false
    end
      
      it 'returns true for https URLs' do
        expect('https://example.com'.valid_url?).to be true
      end
      
      it 'returns true for URLs with paths' do
        expect('https://example.com/path'.valid_url?).to be true
      end
      
      it 'returns true for URLs with query parameters' do
        expect('https://example.com?param=value'.valid_url?).to be true
      end
    end
    
    context 'with invalid URLs' do
      it 'returns false for FTP URLs' do
        expect('ftp://example.com'.valid_url?).to be false
      end
      
      it 'returns false for malformed URLs' do
        expect('not-a-url'.valid_url?).to be false
      end
      
      it 'returns false for empty string' do
        expect(''.valid_url?).to be false
      end
      
      it 'returns false for URLs without protocol' do
        expect('example.com'.valid_url?).to be false
      end
      
      it 'returns false for malformed protocol' do
        expect('https:/example.com'.valid_url?).to be false
      end
      
      it 'returns false for URLs without host' do
        expect('https://'.valid_url?).to be false
      end
      
      it 'returns false for URLs with missing host' do
        expect('https:///path'.valid_url?).to be false
      end
    end
  end
end
