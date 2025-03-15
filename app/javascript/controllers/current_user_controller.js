export default class extends Controller {
  static targets = ["userId"];

  connect() {
    const currentUserId = this.element.dataset.postCurrentUserId;
    if (this.hasUserIdTarget) {
      this.userIdTarget.textContent = currentUserId;
    }
    console.log("Current User ID:", currentUserId);
  }
}
