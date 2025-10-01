# AI Configuration for Website Scraper Service
# Set these environment variables in your deployment

# Provider Selection (choose one)
AI_PROVIDER=ollama              # ollama, groq, together, huggingface, openai

# API Credentials (not needed for Ollama)
AI_API_KEY=your_api_key_here

# Model Selection (provider-specific)
AI_MODEL=llama3.1:8b           # Default for Ollama
# AI_MODEL=llama-3.1-8b-instant  # For Groq
# AI_MODEL=meta-llama/Llama-3.1-8B-Instruct-Turbo  # For Together

# AI Parameters
AI_TEMPERATURE=0.1             # 0.0 to 1.0, lower = more consistent
AI_MAX_TOKENS=50               # Maximum response length

# Custom AI prompt (optional)
OPEN_HOUSE_AI_PROMPT=Your custom prompt here

# Free AI Providers:
# 1. Ollama (local): AI_PROVIDER=ollama, AI_MODEL=llama3.1:8b
# 2. Groq (free tier): AI_PROVIDER=groq, AI_API_KEY=your_key
# 3. Together (free tier): AI_PROVIDER=together, AI_API_KEY=your_key
# 4. Hugging Face (free tier): AI_PROVIDER=huggingface, AI_API_KEY=your_key
