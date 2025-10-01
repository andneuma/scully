class AiService
  require 'httparty'
  require 'pry'

  # AI prompt for date extraction (from ENV variable)
  DEFAULT_PROMPT = <<~PROMPT
    Du bist ein Parser für deutsche Schulwebsites. Extrahiere NUR das Datum von Tag der offenen Tür Veranstaltungen aus dem bereitgestellten HTML-Inhalt.
    
    Regeln:
    - Gib NUR das Datum im Format DD.MM.YYYY zurück (z.B. 15.05.2024)
    - Falls kein klares Datum gefunden wird, gib "NO_DATE" zurück
    - Falls mehrere Daten gefunden werden, gib das erste zurück
    - Gib nur Tag und Monat zurück, falls nur Tag und Monat angegeben sind
    - Ignoriere Uhrzeiten, konzentriere dich nur auf Daten
    - Daten sind im deutschen Format, Monate können gegebenenfalls auch ausgeschrieben sein (z.B. 1. Mai statt 1.05.)
    
    HTML-Inhalt:
  PROMPT

  def initialize
    @api_key = ENV['HUGGINGFACE_API_KEY']
    @model = ENV.fetch('HUGGINGFACE-MODEL-ID', 'openai/gpt-oss-120b:cerebras')
    @temperature = ENV.fetch('AI-TEMPERATURE', '0.1').to_f
    @max_tokens = ENV.fetch('AI-MAX-TOKENS', '500').to_i
  end

  def extract_open_house_date(html_content)
    unless api_key_present?
      Rails.logger.warn "AI Service: HUGGINGFACE-API-KEY not found."
      return "NO_DATE"
    end
    
    prompt = build_prompt(html_content)
    response = call_huggingface_api(prompt)

    return Date.parse(response.strip)
  rescue => e
    Rails.logger.error "AI Service error: #{e.message}"
    "NO_DATE"
  end

  def extract_open_house_dates(html_pieces)
    return "NO_DATE" if html_pieces.empty?
    
    # Combine all HTML pieces
    # combined_html = html_pieces.join("\n\n---\n\n")
    combined_html = html_pieces.first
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
      # if reasoning.present?
      #   Rails.logger.debug "AI reasoning: #{reasoning}"
      # end
      
      content
    else
      Rails.logger.error "Hugging Face Router API error: #{response.code} - #{response.body}"
      nil
    end
  end
end
