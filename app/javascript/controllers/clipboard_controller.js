import { Controller } from "@hotwired/stimulus"

// 投稿案をクリップボードにコピーするボタン
// 使い方: data-controller="clipboard" data-clipboard-text-value="コピーする文"
export default class extends Controller {
  static values = { text: String }
  static targets = ["label"]

  async copy() {
    try {
      await navigator.clipboard.writeText(this.textValue)
      this.showLabel("コピーしました")
    } catch {
      this.showLabel("コピーできませんでした")
    }
  }

  showLabel(text) {
    const original = this.labelTarget.textContent
    this.labelTarget.textContent = text
    setTimeout(() => { this.labelTarget.textContent = original }, 2000)
  }
}
