// School search functionality
document.addEventListener('DOMContentLoaded', function() {
  const searchInput = document.getElementById('school-search-input');
  const searchForm = document.getElementById('school-search-form');
  let searchTimeout;

  if (searchInput && searchForm) {
    // Debounced search as user types
    searchInput.addEventListener('input', function() {
      clearTimeout(searchTimeout);
      searchTimeout = setTimeout(function() {
        performSearch();
      }, 300);
    });

    // Search on form submit
    searchForm.addEventListener('submit', function(e) {
      e.preventDefault();
      performSearch();
    });

    function performSearch() {
      const formData = new FormData(searchForm);
      const params = new URLSearchParams(formData);
      
      // Update URL to maintain state
      const newUrl = `${searchForm.action}?${params}`;
      window.history.pushState({}, '', newUrl);
      
      // Make AJAX request to server
      fetch(newUrl, {
        method: 'GET',
        headers: {
          'Accept': 'text/html',
          'X-Requested-With': 'XMLHttpRequest'
        }
      })
      .then(response => response.text())
      .then(html => {
        // Update the schools container with new results
        const parser = new DOMParser();
        const doc = parser.parseFromString(html, 'text/html');
        const newSchoolsContainer = doc.querySelector('.schools-container');
        
        if (newSchoolsContainer) {
          const currentSchoolsContainer = document.querySelector('.schools-container');
          if (currentSchoolsContainer) {
            currentSchoolsContainer.innerHTML = newSchoolsContainer.innerHTML;
          }
        }
      })
      .catch(error => {
        console.error('Search error:', error);
      });
    }
  }
});