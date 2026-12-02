import { Controller } from "@hotwired/stimulus"

// Filters the games picker by category without losing games already in the list.
export default class extends Controller {
  static targets = ["category", "games"]

  connect() {
    if (this.categoryTarget.value) {
      this.filterGames()
    }
  }

  filterGames() {
    const selectedCategory = this.categoryTarget.value
    const gamesSelect = this.gamesTarget
    if (!selectedCategory) return

    // Remember what is already chosen BEFORE touching the options,
    // so editing a list adds games instead of replacing them.
    const chosen = Array.from(gamesSelect.selectedOptions).map(option => ({
      id: option.value,
      name: option.text
    }))
    const chosenIds = new Set(chosen.map(game => game.id))

    fetch(`/games.json?category=${encodeURIComponent(selectedCategory)}`)
      .then(response => {
        if (!response.ok) throw new Error(`HTTP error! Status: ${response.status}`)
        return response.json()
      })
      .then(games => {
        $(gamesSelect).select2("destroy")
        $(gamesSelect).empty()

        // Games already in the list stay selected, even from other categories
        chosen.forEach(game => gamesSelect.add(new Option(game.name, game.id, true, true)))

        games
          .filter(game => !chosenIds.has(game.id.toString()))
          .forEach(game => gamesSelect.add(new Option(game.name, game.id)))

        $(gamesSelect).select2()
      })
      .catch(error => {
        console.error("Error fetching games:", error)
      })
  }
}
