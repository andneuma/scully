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
    if (this.publicCheckboxTarget.checked) {
      this.sharedUsersSectionTarget.style.display = 'none'
    } else {
      this.sharedUsersSectionTarget.style.display = 'block'
    }
  }
}
