// Tag Autocomplete Functionality
class TagAutocomplete {
  constructor(inputId) {
    this.input = document.getElementById(inputId);
    this.suggestions = [];
    this.currentSuggestionIndex = -1;
    this.suggestionContainer = null;
    
    if (this.input) {
      this.init();
    }
  }

  init() {
    this.createSuggestionContainer();
    this.bindEvents();
  }

  createSuggestionContainer() {
    this.suggestionContainer = document.createElement('div');
    this.suggestionContainer.className = 'tag-suggestions';
    this.suggestionContainer.style.cssText = `
      position: absolute;
      background: white;
      border: 1px solid #ddd;
      border-radius: 4px;
      max-height: 200px;
      overflow-y: auto;
      z-index: 1000;
      display: none;
      width: 100%;
      box-shadow: 0 2px 8px rgba(0,0,0,0.1);
    `;
    
    this.input.parentNode.style.position = 'relative';
    this.input.parentNode.appendChild(this.suggestionContainer);
  }

  bindEvents() {
    this.input.addEventListener('input', this.handleInput.bind(this));
    this.input.addEventListener('keydown', this.handleKeydown.bind(this));
    this.input.addEventListener('blur', this.hideSuggestions.bind(this));
    document.addEventListener('click', this.handleDocumentClick.bind(this));
  }

  handleInput(event) {
    const query = event.target.value;
    const currentTag = this.getCurrentTag(query);
    
    if (currentTag.length >= 2) {
      this.fetchSuggestions(currentTag);
    } else {
      this.hideSuggestions();
    }
  }

  handleKeydown(event) {
    if (!this.suggestionContainer.style.display || this.suggestionContainer.style.display === 'none') {
      return;
    }

    switch (event.key) {
      case 'ArrowDown':
        event.preventDefault();
        this.navigateSuggestions(1);
        break;
      case 'ArrowUp':
        event.preventDefault();
        this.navigateSuggestions(-1);
        break;
      case 'Enter':
        event.preventDefault();
        this.selectSuggestion();
        break;
      case 'Escape':
        this.hideSuggestions();
        break;
    }
  }

  handleDocumentClick(event) {
    if (!this.input.contains(event.target) && !this.suggestionContainer.contains(event.target)) {
      this.hideSuggestions();
    }
  }

  getCurrentTag(input) {
    const cursorPos = this.input.selectionStart;
    const textBeforeCursor = input.substring(0, cursorPos);
    const lastCommaIndex = textBeforeCursor.lastIndexOf(',');
    return textBeforeCursor.substring(lastCommaIndex + 1).trim();
  }

  async fetchSuggestions(query) {
    try {
      const response = await fetch(`/tags/autocomplete?q=${encodeURIComponent(query)}`);
      const suggestions = await response.json();
      this.suggestions = suggestions;
      this.currentSuggestionIndex = -1;
      this.showSuggestions();
    } catch (error) {
      console.error('Error fetching tag suggestions:', error);
      this.hideSuggestions();
    }
  }

  showSuggestions() {
    if (this.suggestions.length === 0) {
      this.hideSuggestions();
      return;
    }

    this.suggestionContainer.innerHTML = '';
    this.suggestions.forEach((suggestion, index) => {
      const item = document.createElement('div');
      item.className = 'suggestion-item';
      item.style.cssText = `
        padding: 8px 12px;
        cursor: pointer;
        border-bottom: 1px solid #eee;
      `;
      item.textContent = suggestion.name;
      
      item.addEventListener('mouseenter', () => {
        this.currentSuggestionIndex = index;
        this.updateHighlight();
      });
      
      item.addEventListener('click', () => {
        this.selectSuggestion(suggestion.name);
      });
      
      this.suggestionContainer.appendChild(item);
    });

    this.suggestionContainer.style.display = 'block';
    this.updateHighlight();
  }

  hideSuggestions() {
    this.suggestionContainer.style.display = 'none';
    this.currentSuggestionIndex = -1;
  }

  navigateSuggestions(direction) {
    if (this.suggestions.length === 0) return;

    this.currentSuggestionIndex += direction;
    
    if (this.currentSuggestionIndex < 0) {
      this.currentSuggestionIndex = this.suggestions.length - 1;
    } else if (this.currentSuggestionIndex >= this.suggestions.length) {
      this.currentSuggestionIndex = 0;
    }

    this.updateHighlight();
  }

  updateHighlight() {
    const items = this.suggestionContainer.querySelectorAll('.suggestion-item');
    items.forEach((item, index) => {
      if (index === this.currentSuggestionIndex) {
        item.style.backgroundColor = '#f0f0f0';
      } else {
        item.style.backgroundColor = 'white';
      }
    });
  }

  selectSuggestion(suggestionName = null) {
    if (suggestionName === null && this.currentSuggestionIndex >= 0) {
      suggestionName = this.suggestions[this.currentSuggestionIndex].name;
    }

    if (suggestionName) {
      this.insertSuggestion(suggestionName);
    }
    
    this.hideSuggestions();
  }

  insertSuggestion(suggestionName) {
    const cursorPos = this.input.selectionStart;
    const textBeforeCursor = this.input.value.substring(0, cursorPos);
    const textAfterCursor = this.input.value.substring(cursorPos);
    
    const lastCommaIndex = textBeforeCursor.lastIndexOf(',');
    const beforeTag = textBeforeCursor.substring(0, lastCommaIndex + 1);
    const afterTag = textAfterCursor;
    
    const newValue = beforeTag + suggestionName + ', ' + afterTag;
    this.input.value = newValue;
    
    // Position cursor after the inserted tag
    const newCursorPos = beforeTag.length + suggestionName.length + 2;
    this.input.setSelectionRange(newCursorPos, newCursorPos);
  }
}

// Initialize tag autocomplete when DOM is loaded
document.addEventListener('DOMContentLoaded', function() {
  new TagAutocomplete('tag-input');
});
