0.34.1, iPhone only, upright only

This build is for measuring. It has the same game as 0.34.0, three fixes and a hidden performance readout.

Performance readout:
- Turn it on: Open Test notes from the main menu and tap Performance readout. It stays on between launches. Four small lines show in the top left corner.
- FRAME: The time between frames over the last 300 frames, in ms: the average, the 95th percentile and the worst. At 120 Hz a smooth game reads about 8.3, at 60 Hz about 16.7.
- WORST: The longest frame since you turned it on, the screen it was on, and any art that loaded during it. Hitches is how many frames took 50 ms or more.
- TEX: The memory the pictures use now, and the most so far. MEM, if it shows, is the rest of the game's memory.
- LOAD: How many pictures were read from storage during play, then the last one and the slowest, each with its time in ms.
- Send: A screenshot of the readout after a whole 4 player match. Also one right after any slowdown or short load you notice, and what you were doing then.

Fixes:
- Sin pick: Opening it froze for about two seconds on a PC, because the room behind it was rebuilt on every frame of the card's rise. Check it opens smoothly now.
- Turn change: The next player's window loads while the phone is passed, so it moves as soon as their turn starts.
- Portraits: A moving window should no longer shimmer or look fuzzy. It may look a little softer than before.
