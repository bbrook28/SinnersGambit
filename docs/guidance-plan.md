# Guidance plan: one cue that shows a first-time player what to tap next

Status (Ben, 2026-11-29, second version): one "tap this next" cue everywhere, the edge pulse. Cues c, a and b are built (below, "Built"); the other moments are a plan, not built. No verdicts on how anything looks: Ben judges every cue on a phone, and motion cannot be judged from stills. The clips for c, a and b are local files under `build/cue_clips/` (gitignored), recorded at 440 x 956.

Sizes: the three supported sizes only, 393 x 852, 402 x 874 and 440 x 956 (`TableScreen.SUPPORTED`). Line numbers are of `ui/table_screen.gd` at the commit that adds this version.

## The one cue

- What moves: the edge of the thing to tap. A glow grows out of it and shrinks back, 0.9 s a cycle, 3 cycles (`cue_cycle`, `cue_cycles`). Target windows pulse their own arched edge (`_Arch.pulse`, `ui/table_screen.gd:5042`); tokens and the bottom button get a ring drawn round them that pulses the same way (`_Ring`, `ui/table_screen.gd:5009`). Nothing changes size or place, so a tap lands where the finger expects.
- When it starts: when a new "tap this next" moment begins (`_cue_targets`, `ui/table_screen.gd:5110`; `_cue_update`, `ui/table_screen.gd:5160`, run after every redraw and when a roll has landed).
- When it stops: on any tap (`_input` stops it at once; a tap that redraws the page leaves the same moment unpulsed).
- When nothing is tapped: 4 s after the pulse (`cue_idle`) it pulses again, at most 3 times a moment (`CUE_IDLE_MAX`; `_cue_wait`, `ui/table_screen.gd:5209`).
- While a card is up (a Sin card, the Menu, the log, How to play) or a roll is landing, it waits.
- Reduce Motion: the game reads the phone's setting at start and on every resume (`DisplayServer.accessibility_should_reduce_animation`, `_read_reduce_motion`, `ui/table_screen.gd:5104`). With it on nothing pulses or repeats; the same things keep a still form while the moment lasts: a thicker edge with a fixed glow on a window, a fixed 2 pt outline on a token or the bottom button.
- Dropped from the first version: the token lift, the light sweep on the bottom button and the glow swells. Flights stay, for "something happened" (a die or points moving), never for "tap this".

## Built: the three that had to be solved

### c. Picking a player to attack

Before: the windows that can be hit had a still 3 pt teal edge and a badge (`_arch_window`; `_window_marks`). Capture: `build/v2shots/target_picking_iphone.png`.
Now: when an ability that needs a target is armed, the teal edges of the windows that can be hit pulse. Reduce Motion: the thicker teal edge. Test: `test_cues` ("c (the target windows)"). Clip: `build/cue_clips/cue_c.mp4`.

### a. Using an ability

Before: usable tokens were still outlines like the others (`_token`). Capture: `build/v2shots/after_roll_iphone.png`.
Now: when the turn's tokens can be used (after the roll lands; at the start of the turn for Hubris and Glance), the usable tokens pulse; off ones do not. Arming one moves the cue to what comes next (c, or b for Confirm). Reduce Motion: a fixed outline on the usable tokens. Test: `test_cues` ("a (the usable tokens)"). Clip: `build/cue_clips/cue_a.mp4`.

### b. The next move, and when to end the turn

Before: the bottom button was the same gold all turn, whether End turn was one choice of several or the only thing left (`_bottom_v2`). Capture: `build/v2shots/result_bite_iphone.png`.
Now: the bottom button pulses when it is what to tap: Confirm for Feast, Superiority and a Grasp copy ("Feast: 4 to the pot, +90", `_confirm_primary`, `ui/table_screen.gd:5846`), Roll with Hubris or Glance, Roll before anything else is possible, and End turn when nothing else is left. While a token can still be used, the cue is on the tokens (a), never on End turn. Reduce Motion: a fixed outline on the bottom button. Tests: `test_cues` ("b (Confirm on the bottom button)", "b (End turn, the only thing left)"). Clips: `build/cue_clips/cue_b_confirm.mp4`, `build/cue_clips/cue_b_end.mp4`.

## The other moments (plan, not built)

Each uses the same pulse where something is to be tapped, and a flight where something happened. Reduce Motion: the still form, or the change shown at once.

### Strike and Deal: the choice card

Today: the chooser's name where the score was, and two buttons the table's width, each with a second line ("You lose 50 points"; "Back after <name>'s / next turn"), the score and its line hidden under it (`_choice_card`, `ui/table_screen.gd:5993`). The phone may still be in the striker's hand.
Cue: both buttons pulse as the card comes up (the chooser must pick one); idle as above. Reduce Motion: the fixed outline on both.

### Whose turn it is after the pass

Today: the pass page (`_page_pass`, `ui/table_screen.gd:6260`) names the player in their colour over their Sin's window; "I'm <name>" is the one button.
Cue: "I'm <name>" pulses; on the turn screen the cue goes straight to Roll (b). Reduce Motion: the fixed outline.

### Points moving between players (Deal, The Vig, Strike, Bite)

Today: the plates count to the new totals with a gold or red flash (`_show_points`, `ui/table_screen.gd:2722`); the hit window shows the change.
Cue: no pulse (nothing to tap). A flight: the amount flies from the payer's plate to the receiver's (0.5 s, as a die does, `_fly`, `ui/table_screen.gd:4295`). Reduce Motion: no flight; the counts change at once.

### A die leaving or arriving (buy, Feast, loan out and home, Allure, Glance)

Today: buy, Feast and a lent die fly (`_fly`); a die going home, Glance's copy and Allure's swap do not.
Cue: flights for the three that do not fly yet. Reduce Motion: the die appears in its new place.

### The roll landing and its score

Today: the dice pop in one after another and the totals wait until the last has landed (`_pop_dice`, `ui/table_screen.gd:2741`; `_reveal_now`, `ui/table_screen.gd:4815`).
Cue: when the last die lands, the tokens or the bottom button pulse (a or b): that is built. Reduce Motion: no pop; the dice and totals at once.

### Purgatory in and out

Today: the low dice light red one by one, the window darkens, PURGATORY fades in (`_purgatory_sequence`, `ui/table_screen.gd:4356`); End turn is the only button.
Cue: End turn pulses (b, built). Out of Purgatory: the freeing die's ring draws in and the window brightens again. Reduce Motion: the end states at once.

### The final round and the score to beat

Today: the gold FINAL ROUND · BEAT n box takes the round's place in the top bar (`_final_banner`, `ui/table_screen.gd:4769`).
Cue: no pulse (nothing to tap). The box drops in once when the final round begins. Reduce Motion: it appears.

### The win

Today: the winner's window, "<name> wins", the standings, Restart match (`_page_win`, `ui/table_screen.gd:6301`).
Cue: Restart match pulses once after the page settles; no idle repeats. Reduce Motion: the fixed outline.

## Reading audit (the three sizes)

Every place with more than two lines of sentence text (EB Garamond), measured on screen at 393 x 852, 402 x 874 and 440 x 956 (`build/reading_audit.gd`, `build/probe_lines.gd`, `build/probe_sincard.gd`; local). The line counts were the same at all three sizes. No turn-screen hint, pass-page line or log line runs past two lines in the tested states.

| Where | Words | Lines | Scrolls |
|---|---|---|---|
| How to play, card 1 ("Reach 1000 and that round is the last ...") | 17 | 3 | no |
| How to play, card 3 (Purgatory) | 32 | 4 | no |
| How to play, card 5 ("Each Sin has two abilities ...") | 18 | 3 | no |
| Sin card, Wrath: Spark of Rage | 38 | 4 | no |
| Sin card, Wrath: Vengeful Strike | 46 | 6 | no |
| Sin card, Greed: Cut a Deal | 31 | 5 | no |
| Sin card, Lust: Whisper of Desire | 33 | 5 | no |
| Sin card, Lust: Entangling Allure | 40 | 6 | no |
| Sin card, Envy: Green-Eyed Glance | 43 | 6 | no |
| Sin card, Envy: Jealous Grasp | 41 | 6 | no |
| Sin card, Pride: Hubris | 35 | 5 | no |
| Sin card, Pride: Superiority | 39 | 6 | no |
| Sin card, Gluttony: Feast | 19 | 3 | no |
| Sin card, Gluttony: Voracious Bite | 34 | 5 | no |
| Sin card, Sloth: Slow Drip | 17 | 3 | no |
| Sin card, Sloth: Lethargic Aura | 44 | 6 | no |
| Confirm, Restart match ("Same players, same Sins ...") | 28 | 3 | no |
| Test notes (the what-to-test text) | 365 | 45 | yes |

The Sin card is the same on the Sin pick and on a tapped window; the in-match card sits in a scroll box, and at the three sizes no Sin's card needs it (every one fits). The Greed Vig line (15 words) is 2 lines.

## A shorter Sin card (proposal, not applied)

The card today is each ability's name, then its price line ("Free." for Tier 1; "Costs N. Opens when you reach 350 points." for Tier 2, plus "Free in the final round, or when you trail the leader by 150 or less." for Strike, Superiority, Bite and Aura), then the card text (`sin_card_words`; `game/sins.gd`). The proposal keeps every rule the code applies and moves the shared price words into one line under the Sin's name ("Second ability: opens at 350 points."), with each Tier 2 cost in its name ("Vengeful Strike (50)") and "Free late" as a short tag where it applies. Old words are as on screen; new words are a draft for Ben.

| Ability | Old (as on screen) | New (draft) |
|---|---|---|
| Spark of Rage | Free. Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round. | Free. A player rerolls their highest 5 or 6. If it lands 1, 2 or 3 it scores nothing and they lose 10. Once a round. |
| Vengeful Strike | Costs 50. Opens when you reach 350 points. Free in the final round, or when you trail the leader by 150 or less. The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running. | (50, free late) They choose: lose 50, or lend you a die for your next 2 turns. Not the same player twice running. |
| The Vig | Always on. When another player buys a die, 20 of its price goes to you. | Always on. You get 20 of every die another player buys. |
| Cut a Deal | Costs 30. Opens when you reach 350 points. The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running. | (30) They choose: pay you 50, or lend you a die for your next turn. Not the same player twice running. |
| Whisper of Desire | Free. Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running. | Free. Before scoring, swap your lowest die for a player's highest (not if it takes you to 1000). Not two turns running. |
| Entangling Allure | Costs 10. Opens when you reach 350 points. Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them. | (10) Two players who rolled the same number each pick a die in secret. A match: you keep one. No match: they swap them. |
| Green-Eyed Glance | Free. Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running. | Free. Before you roll, one die copies the highest die shown (in Purgatory, the highest 1, 2 or 3) and is not rolled. Not two turns running. |
| Jealous Grasp | Costs 20. Opens when you reach 350 points. Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running. | (20) Copy Spark, Whisper or Feast used since your last turn, or Slow Drip if it paid out. Not the same one twice running. |
| Hubris | Free. Declare before you roll. If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50. | Free. Before you roll: beat the last roll of the player before you for 80 more, or score 0. The match's first roll must beat 50. |
| Superiority | Costs 40. Opens when you reach 350 points. Free in the final round, or when you trail the leader by 150 or less. Armed until your next turn. The first player who uses an ability on you loses 20. | (40, free late) Until your next turn, the first player to use an ability on you loses 20. |
| Feast | Free. Your lowest 4, 5 or 6 goes to the pot and you gain 90. Not two turns running. | Free. Your lowest 4, 5 or 6 goes to the pot for 90. Not two turns running. |
| Voracious Bite | Costs 20. Opens when you reach 350 points. Free in the final round, or when you trail the leader by 150 or less. Steal 20 from a player. Not the same player twice running. | (20, free late) Steal 20 from a player. Not the same player twice running. |
| Slow Drip | Always on. When your roll scores under 120 and you are not in Purgatory, gain 40 more. | Always on. A roll under 120 scores 40 more (not in Purgatory). |
| Lethargic Aura | Costs 30. Opens when you reach 350 points. Free in the final round, or when you trail the leader by 150 or less. On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10. | (30, free late) Next turn, a player rolls one die twice and keeps the lower. You gain 10. |

"Free late" would be explained once, on the card's shared line: "Free late: in the final round, or when you trail the leader by 150 or less." Not applied: the card words (`game/sins.gd`) and the card layout are unchanged until Ben rules.
