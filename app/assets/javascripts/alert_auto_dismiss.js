// Auto-dismiss alerts after specified time
document.addEventListener('DOMContentLoaded', function() {
  const alerts = document.querySelectorAll('[data-auto-dismiss]');
  
  alerts.forEach(function(alert) {
    const dismissTime = parseInt(alert.getAttribute('data-auto-dismiss'));
    
    if (dismissTime && dismissTime > 0) {
      setTimeout(function() {
        // Use Bootstrap's alert dismiss functionality
        const closeButton = alert.querySelector('.btn-close');
        if (closeButton) {
          closeButton.click();
        } else {
          // Fallback: manually remove the alert
          alert.classList.remove('show');
          alert.classList.add('fade');
          setTimeout(function() {
            alert.remove();
          }, 150); // Wait for fade animation
        }
      }, dismissTime);
    }
  });
});
