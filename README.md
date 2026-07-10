# Pinaki 3D Godot Prototype

Open this repository folder in Godot 4.x and run `scenes/Main.tscn`.

## Prototype Controls

The prototype supports touch/click interaction:

- Tap local hand cards to select them.
- Tap the draw deck or press `Draw`.
- Tap a discard card to highlight that card and every card above it, then press `Take`.
- Press `Discard` to discard the first selected hand card.
- Press `Suit` or `Rank` to sort the local hand.
- Select one card and press `←` or `→` for manual arrangement.
- Select 3+ cards and press `Meld` to open a valid sequence.
- Press `Extend` to add selected cards to the local team meld.

Keyboard shortcuts while testing:

- `D`: draw from deck.
- `F`: discard selected card.
- `S`: sort by suit.
- `R`: sort by rank.

## Visual Direction

This is a procedural low-poly prototype:

- First-person seated camera.
- Muted lavender card table.
- Pastel placeholder opponents.
- Hidden opponent hands with visible card backs and card counts.
- Physical local hand fan.
- Short card movement animations.
- Soft Pinaki glow and sparkle reveal for drawn 2 cards.

The scene intentionally avoids detailed characters, realism, casino styling, dark atmosphere, and asset-heavy environments.

## Notes

This project has been launched through the installed Godot MCP server and currently runs without debug errors. The next tuning pass should happen on a real mobile viewport/device to adjust card spacing, camera comfort, and touch target sizes.
