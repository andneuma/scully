// Configure your import map in config/importmap.rb. Read more: https://github.com/rails/importmap-rails

import { Application } from "@hotwired/stimulus"
import "controllers/index"

const application = Application.start()

// Configure Stimulus development experience
application.debug = true
window.Stimulus = application

console.log("Stimulus application started")
console.log("Available controllers:", application.router.modulesByIdentifier)

// Global function for filter toggle
window.toggleFilterSidebar = function() {
  console.log("toggleFilterSidebar called")
  alert("Filter toggle clicked!") // Temporary debug
  
  const filterColumn = document.getElementById('filterColumn')
  const contentColumn = document.getElementById('contentColumn')
  const showFiltersBtn = document.getElementById('showFiltersBtn')
  
  if (!filterColumn || !contentColumn) {
    console.error("Required elements not found")
    return
  }
  
  // Toggle classes
  if (filterColumn.classList.contains('col-lg-3')) {
    // Hide filter
    filterColumn.classList.remove('col-lg-3')
    filterColumn.classList.add('col-lg-0')
    contentColumn.classList.remove('col-lg-9')
    contentColumn.classList.add('col-lg-12')
    
    // Show show filters button
    if (showFiltersBtn) {
      showFiltersBtn.classList.remove('d-none')
    }
  } else {
    // Show filter
    filterColumn.classList.remove('col-lg-0')
    filterColumn.classList.add('col-lg-3')
    contentColumn.classList.remove('col-lg-12')
    contentColumn.classList.add('col-lg-9')
    
    // Hide show filters button
    if (showFiltersBtn) {
      showFiltersBtn.classList.add('d-none')
    }
  }
}

// School comments functionality
window.toggleReplyForm = function(commentId) {
  console.log('toggleReplyForm called for comment:', commentId);
  
  // Hide main comment form
  const mainCommentForm = document.querySelector('.comment-form');
  const createBtn = document.querySelector('.create-comment-btn');
  if (mainCommentForm && createBtn) {
    mainCommentForm.classList.remove('d-block');
    mainCommentForm.classList.add('d-none');
    createBtn.style.display = 'block';
  }
  
  // Hide all other reply forms
  document.querySelectorAll('.reply-form').forEach(form => {
    if (form.dataset.commentId != commentId) {
      form.classList.remove('d-block');
      form.classList.add('d-none');
    }
  });
  
  // Toggle current reply form
  const replyForm = document.querySelector(`.reply-form[data-comment-id="${commentId}"]`);
  if (replyForm) {
    if (replyForm.classList.contains('d-none')) {
      replyForm.classList.remove('d-none');
      replyForm.classList.add('d-block');
      console.log('Showing reply form for comment:', commentId);
    } else {
      replyForm.classList.remove('d-block');
      replyForm.classList.add('d-none');
      console.log('Hiding reply form for comment:', commentId);
    }
  }
}

window.hideReplyForm = function(commentId) {
  console.log('hideReplyForm called for comment:', commentId);
  const replyForm = document.querySelector(`.reply-form[data-comment-id="${commentId}"]`);
  if (replyForm) {
    replyForm.classList.remove('d-block');
    replyForm.classList.add('d-none');
    console.log('Reply form hidden for comment:', commentId);
  }
}

window.toggleReplies = function(commentId) {
  console.log('toggleReplies called for comment:', commentId);
  const repliesContainer = document.querySelector(`.replies[data-comment-id="${commentId}"]`);
  const toggleBtn = document.querySelector(`.toggle-replies-btn[data-comment-id="${commentId}"]`);
  const toggleText = toggleBtn.querySelector('.toggle-text');
  const icon = toggleBtn.querySelector('i');
  
  if (repliesContainer && toggleBtn) {
    if (repliesContainer.classList.contains('d-none')) {
      repliesContainer.classList.remove('d-none');
      repliesContainer.classList.add('d-block');
      toggleText.textContent = 'Antworten verstecken';
      icon.className = 'fas fa-minus-circle me-1';
      console.log('Showing replies for comment:', commentId);
    } else {
      repliesContainer.classList.remove('d-block');
      repliesContainer.classList.add('d-none');
      // Get the original reply count from the button's data attribute
      const originalText = toggleBtn.getAttribute('data-original-text');
      toggleText.textContent = originalText;
      icon.className = 'fas fa-plus-circle me-1';
      console.log('Hiding replies for comment:', commentId);
    }
  }
}

window.toggleCommentForm = function() {
  console.log('toggleCommentForm called');
  const commentForm = document.querySelector('.comment-form');
  const createBtn = document.querySelector('.create-comment-btn');
  
  // Hide all reply forms
  document.querySelectorAll('.reply-form').forEach(form => {
    form.classList.remove('d-block');
    form.classList.add('d-none');
  });
  
  if (commentForm && createBtn) {
    if (commentForm.classList.contains('d-none')) {
      commentForm.classList.remove('d-none');
      commentForm.classList.add('d-block');
      createBtn.style.display = 'none';
      console.log('Showing comment form');
    } else {
      commentForm.classList.remove('d-block');
      commentForm.classList.add('d-none');
      createBtn.style.display = 'block';
      console.log('Hiding comment form');
    }
  }
}

window.hideCommentForm = function() {
  console.log('hideCommentForm called');
  const commentForm = document.querySelector('.comment-form');
  const createBtn = document.querySelector('.create-comment-btn');
  
  if (commentForm && createBtn) {
    commentForm.classList.remove('d-block');
    commentForm.classList.add('d-none');
    createBtn.style.display = 'block';
    console.log('Comment form hidden');
  }
}

export { application }