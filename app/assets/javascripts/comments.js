// Comments functionality
console.log('Comments JavaScript loaded');

document.addEventListener('DOMContentLoaded', function() {
  console.log('DOM loaded, setting up comment handlers');
  
  // Handle reply button clicks
  document.addEventListener('click', function(e) {
    console.log('Click detected:', e.target);
    
    if (e.target.closest('.reply-btn')) {
      console.log('Reply button clicked');
      e.preventDefault();
      const replyBtn = e.target.closest('.reply-btn');
      const commentId = replyBtn.dataset.commentId;
      console.log('Comment ID:', commentId);
      
      const replyForm = document.querySelector(`.reply-form[data-comment-id="${commentId}"]`);
      console.log('Reply form found:', replyForm);
      
      if (replyForm) {
        // Hide all other reply forms
        document.querySelectorAll('.reply-form').forEach(form => {
          if (form !== replyForm) {
            form.style.display = 'none';
          }
        });
        
        // Toggle current reply form
        if (replyForm.style.display === 'none' || replyForm.style.display === '') {
          replyForm.style.display = 'block';
          console.log('Showing reply form');
        } else {
          replyForm.style.display = 'none';
          console.log('Hiding reply form');
        }
      }
    }
    
    // Handle cancel reply button clicks
    if (e.target.closest('.cancel-reply')) {
      console.log('Cancel reply clicked');
      e.preventDefault();
      const cancelBtn = e.target.closest('.cancel-reply');
      const commentId = cancelBtn.dataset.commentId;
      const replyForm = document.querySelector(`.reply-form[data-comment-id="${commentId}"]`);
      
      if (replyForm) {
        replyForm.style.display = 'none';
        console.log('Reply form hidden');
      }
    }
  });
});
