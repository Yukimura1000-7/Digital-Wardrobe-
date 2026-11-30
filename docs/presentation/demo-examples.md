# Smart Wardrobe - Demo Examples

## Demo Example 1 - "First day user"

**Goal:** Show onboarding and first value in under 2 minutes.

1. Register a new account (`demo+new@smartwardrobe.app`).
2. Add 3 items:
  - Black hoodie (Top, Casual, Black, AllYear)
  - Blue jeans (Bottom, Casual, Blue, AllYear)
  - White sneakers (Shoes, Casual, White, AllYear)
3. Open wardrobe and show instant search: type `hoodie`.
4. Open outfit recommendations and select mood `Relaxed`.
5. Explain generated look and weather context.

---

## Demo Example 2 - "Power user with style profile"

**Goal:** Demonstrate personalization.

1. Use prepared account (`demo+pro@smartwardrobe.app`).
2. Open Profile -> Style Preferences:
  - Preferred styles: `Business`, `Classic`
  - Preferred colors: `Navy`, `White`, `Gray`
3. Open recommendations and choose `Professional` mood.
4. Show resulting outfits and like/dislike actions.
5. Open outfit history to show feedback loop.

---

## Demo Example 3 - "Weather-aware suggestion"

**Goal:** Show real-life context support.

1. Ensure profile city is set (e.g., Moscow).
2. Open recommendations.
3. Explain weather hint in UI and outfit card weather info.
4. Compare results with another mood to show dynamic behavior.

---

## Demo Example 4 - "Wardrobe lifecycle"

**Goal:** Show CRUD stability.

1. Add item with photo.
2. Verify item appears immediately in grid (no manual page refresh).
3. Open item details.
4. Delete item.
5. Verify item disappears from wardrobe list.

---

## Presenter Notes

- Keep each flow under 60-90 seconds.
- Always narrate user value, not only technical steps.
- If weather provider is unavailable, continue with mood-only recommendation narrative.