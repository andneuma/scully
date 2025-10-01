class AiService
  require 'httparty'

  # AI prompt for date extraction (from ENV variable)
  DEFAULT_PROMPT = <<~PROMPT
    You are a German school website parser. Extract ONLY the date of open house events from the provided HTML content.
    
    Rules:
    - Return ONLY the date in format DD.MM.YYYY
    - If no clear date is found, return "NO_DATE"
    - If multiple dates are found, return the first one
    - Use current year if only day and month are provided
    - Ignore times, focus only on dates
    - Dates will be in german format
    
    HTML content:
  PROMPT

  def initialize
    @api_key = ENV['HUGGINGFACE-API-KEY']
    @model = ENV.fetch('HUGGINGFACE-MODEL-ID', 'openai/gpt-oss-120b:cerebras')
    @temperature = ENV.fetch('AI-TEMPERATURE', '0.1').to_f
    @max_tokens = ENV.fetch('AI-MAX-TOKENS', '50').to_i
  end

  def extract_open_house_date(html_content)
    return "NO_DATE" unless api_key_present?
    
    begin
      prompt = build_prompt(html_content)
      response = call_huggingface_api(prompt)
      validate_and_parse_response(response)
    rescue => e
      Rails.logger.error "AI Service error: #{e.message}"
      "NO_DATE"
    end
  end

  def extract_open_house_dates(html_pieces)
    return "NO_DATE" if html_pieces.empty?
    
    # Combine all HTML pieces
    combined_html = html_pieces.join("\n\n---\n\n")
    extract_open_house_date(combined_html)
  end

  def self.extract_open_house_date(html_content)
    new.extract_open_house_date(html_content)
  end

  def self.extract_open_house_dates(html_pieces)
    new.extract_open_house_dates(html_pieces)
  end

  private

  def api_key_present?
    @api_key.present?
  end


  def build_prompt(html_content)
    custom_prompt = ENV['OPEN_HOUSE_AI_PROMPT']
    base_prompt = custom_prompt.present? ? custom_prompt : DEFAULT_PROMPT
    "#{base_prompt}\n\n#{html_content}"
  end


  def call_huggingface_api(prompt)
    # Build request body with standard parameters
    request_body = {
      model: @model,
      messages: [{ role: "user", content: prompt }],
      max_tokens: @max_tokens,
      temperature: @temperature,
      stream: false
    }
    
    response = HTTParty.post(
      "https://router.huggingface.co/v1/chat/completions",
      headers: {
        'Authorization' => "Bearer #{@api_key}",
        'Content-Type' => 'application/json'
      },
      body: request_body.to_json
    )
    
    # Parse the response
    if response.success?
      parsed_response = JSON.parse(response.body)
      content = parsed_response.dig("choices", 0, "message", "content")
      reasoning = parsed_response.dig("choices", 0, "message", "reasoning")
      
      # Log reasoning for debugging (optional)
      if reasoning.present?
        Rails.logger.debug "AI reasoning: #{reasoning}"
      end
      
      content
    else
      Rails.logger.error "Hugging Face Router API error: #{response.code} - #{response.body}"
      nil
    end
  end


  def validate_and_parse_response(response)
    result = response&.strip
    
    # Validate the response format (DD.MM.YYYY)
    if result&.match?(/\d{1,2}\.\d{1,2}\.\d{4}/)
      result
    else
      "NO_DATE"
    end
  end
end
