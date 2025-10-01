require 'rails_helper'

RSpec.describe AiService, type: :service do
  let(:service) { described_class.new }
  let(:sample_html) do
    <<~HTML
      <html>
        <body>
          <h1>Tag der offenen Tür</h1>
          <p>Am 15.03.2024 findet unser Tag der offenen Tür statt.</p>
        </body>
      </html>
    HTML
  end

  describe '#extract_open_house_date' do
    context 'when AI_PROVIDER is set to huggingface' do
      before do
        allow(ENV).to receive(:fetch).with('AI_PROVIDER', 'huggingface').and_return('huggingface')
        allow(ENV).to receive(:[]).with('HF_TOKEN').and_return('test_api_key')
        allow(ENV).to receive(:[]).with('OPEN_HOUSE_AI_PROMPT').and_return(nil)
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_MODEL_ID', 'openai/gpt-oss-120b:cerebras').and_return('openai/gpt-oss-120b:cerebras')
        allow(ENV).to receive(:fetch).with('AI_TEMPERATURE', '0.1').and_return('0.1')
        allow(ENV).to receive(:fetch).with('AI_MAX_TOKENS', '50').and_return('50')
      end

      context 'when API key is present' do
        it 'calls the Hugging Face API' do
          # Mock HTTParty response
          mock_response = double('HTTParty::Response')
          allow(mock_response).to receive(:success?).and_return(true)
          allow(mock_response).to receive(:body).and_return('{"choices": [{"message": {"content": "15.03.2024", "reasoning": "Extracted date from HTML content"}}]}')
          
          allow(HTTParty).to receive(:post).and_return(mock_response)

          service.extract_open_house_date(sample_html)
          
          expect(HTTParty).to have_received(:post).with(
            "https://router.huggingface.co/v1/chat/completions",
            headers: {
              'Authorization' => 'Bearer test_api_key',
              'Content-Type' => 'application/json'
            },
            body: anything
          )
        end
      end

      context 'when API key is missing' do
        before do
          allow(ENV).to receive(:[]).with('HF_TOKEN').and_return(nil)
        end

        it 'returns NO_DATE' do
          result = service.extract_open_house_date(sample_html)
          expect(result).to eq('NO_DATE')
        end
      end
    end

    context 'when response contains valid date' do
      before do
        allow(ENV).to receive(:fetch).with('AI_PROVIDER', 'huggingface').and_return('huggingface')
        allow(ENV).to receive(:[]).with('HF_TOKEN').and_return('test_api_key')
        allow(ENV).to receive(:[]).with('OPEN_HOUSE_AI_PROMPT').and_return(nil)
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_MODEL_ID', 'openai/gpt-oss-120b:cerebras').and_return('openai/gpt-oss-120b:cerebras')
        allow(ENV).to receive(:fetch).with('AI_TEMPERATURE', '0.1').and_return('0.1')
        allow(ENV).to receive(:fetch).with('AI_MAX_TOKENS', '50').and_return('50')
      end

      it 'returns the extracted date' do
        # Mock HTTParty response
        mock_response = double('HTTParty::Response')
        allow(mock_response).to receive(:success?).and_return(true)
        allow(mock_response).to receive(:body).and_return('{"choices": [{"message": {"content": "15.03.2024", "reasoning": "Extracted date from HTML content"}}]}')
        
        allow(HTTParty).to receive(:post).and_return(mock_response)

        result = service.extract_open_house_date(sample_html)
        expect(result).to eq('15.03.2024')
      end
    end

    context 'when response does not contain valid date' do
      before do
        allow(ENV).to receive(:fetch).with('AI_PROVIDER', 'huggingface').and_return('huggingface')
        allow(ENV).to receive(:[]).with('HF_TOKEN').and_return('test_api_key')
        allow(ENV).to receive(:[]).with('OPEN_HOUSE_AI_PROMPT').and_return(nil)
        allow(ENV).to receive(:fetch).with('HUGGINGFACE_MODEL_ID', 'openai/gpt-oss-120b:cerebras').and_return('openai/gpt-oss-120b:cerebras')
        allow(ENV).to receive(:fetch).with('AI_TEMPERATURE', '0.1').and_return('0.1')
        allow(ENV).to receive(:fetch).with('AI_MAX_TOKENS', '50').and_return('50')
      end

      it 'returns NO_DATE' do
        # Mock HTTParty response
        mock_response = double('HTTParty::Response')
        allow(mock_response).to receive(:success?).and_return(true)
          allow(mock_response).to receive(:body).and_return('{"choices": [{"message": {"content": "No date found", "reasoning": "No clear date found in HTML"}}]}')
        
        allow(HTTParty).to receive(:post).and_return(mock_response)

        result = service.extract_open_house_date(sample_html)
        expect(result).to eq('NO_DATE')
      end
    end
  end

  describe '#extract_open_house_dates' do
    let(:html_pieces) { [sample_html, '<p>Another event on 20.04.2024</p>'] }

    it 'combines HTML pieces and extracts date' do
      allow(ENV).to receive(:fetch).with('AI_PROVIDER', 'huggingface').and_return('huggingface')
      allow(ENV).to receive(:[]).with('HF_TOKEN').and_return('test_api_key')
      allow(ENV).to receive(:[]).with('OPEN_HOUSE_AI_PROMPT').and_return(nil)
      allow(ENV).to receive(:fetch).with('HUGGINGFACE_MODEL_ID', 'openai/gpt-oss-120b:cerebras').and_return('openai/gpt-oss-120b:cerebras')
      allow(ENV).to receive(:fetch).with('AI_TEMPERATURE', '0.1').and_return('0.1')
      allow(ENV).to receive(:fetch).with('AI_MAX_TOKENS', '50').and_return('50')

      # Mock HTTParty response
      mock_response = double('HTTParty::Response')
      allow(mock_response).to receive(:success?).and_return(true)
      allow(mock_response).to receive(:body).and_return('{"choices": [{"message": {"content": "15.03.2024"}}]}')
      
      allow(HTTParty).to receive(:post).and_return(mock_response)

      result = service.extract_open_house_dates(html_pieces)
      expect(result).to eq('15.03.2024')
    end
  end
end
