import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["publicCheckbox", "sharedUsersSection"]

  connect() {
    this.toggleSharedUsersSection()
  }

  togglePublic() {
    this.toggleSharedUsersSection()
  }

  toggleSharedUsersSection() {
    // Always show the email addresses field - users can enter emails regardless of public/private setting
    this.sharedUsersSectionTarget.style.display = 'block'
  }
}
