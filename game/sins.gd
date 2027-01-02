## The Sin cards: each Sin's two abilities, in the words of docs/step1-rules.md. Since Stage 11d1 the words are Stage
## 11c's rewrite, reworded in #118 (Ben, 2026-12-26: "Read and approved"); 11c's were (build/main_screen/handoff_stage_11c.md, section 3; Ben's card "Ability text: section 3's proposed
## words for all seven Sins"), with "Free in the final round, or within 150 of the leader." on the four attacks.
## The numbers that the rules use are in game/config.gd; what each ability does is in game/rules.gd. "t1" and "t2" are
## the card's first and second ability (the second has a cost); both open in round 2 (cfg.abilities_round).
## Shorter since 2026-12-29 (Ben's card "Right as drafted (Recommended)"). "|": what follows is the dimmer line under the main
## words (ui/table/pages.gd, _sin_sheet).
extends RefCounted

## The line on the four abilities that go free late (Rules.FREE_KEYS; the 150 is cfg.free_gap).
const FREE_LINE := "Free in Danse Macabre, or when you’re 150 points or less behind the leader."
## ... and on the two-player cards, whose words Ben kept (his card "Leave them (Recommended)", 2027-01-01).
const TWO_FREE_LINE := "Free once a player reaches 700, or within 150 of the leader."

const INFO := {
	"wrath": {
		"t1": {"key": "spark", "name": "Spark of Rage", "text": "Once a round, on any player’s turn, make a player reroll a 6, or a 5 if they have no 6. If the new roll is a 1,\u00a02,\u00a0or\u00a03, it scores 0 and they lose 10 points."},
		"t2": {"key": "strike", "name": "Vengeful Strike", "text": "Pick a player. They choose: lose 50 points, or lend you a die for your next 2 turns.|You can’t pick the same player twice in a row. " + FREE_LINE}},
	"greed": {
		"t1": {"key": "tribute", "name": "Tribute", "text": "When another player gains points from an ability, you gain a sixth of that.|It’s rounded down to the nearest 10, and they lose nothing. You gain nothing while you’re in Purgatory."},
		"t2": {"key": "deal", "name": "Cut a Deal", "text": "Pick a player. They choose: pay you 50 points, or lend you a die for your next turn.|You can’t pick the same player twice in a row."}},
	"lust": {
		"t1": {"key": "whisper", "name": "Whisper of Desire", "text": "Before your roll scores, swap your lowest die for a player’s highest.|It costs 50 points if your roll would send you to Purgatory. It can’t bring you to 1000. You can’t use it two turns in a row."},
		"t2": {"key": "charm", "name": "Charm", "text": "Borrow a player’s die for your next turn.|You can’t pick a player in Purgatory, or the same player twice in a row."}},
	"envy": {
		"t1": {"key": "glance", "name": "Green-Eyed Glance", "text": "Before you roll, one of your dice copies the highest die another player shows, minus\u00a01.|In Purgatory, it copies their highest 1,\u00a02,\u00a0or\u00a03 as it is."},
		"t2": {"key": "grasp", "name": "Jealous Grasp", "text": "Copy an ability another player used since your last turn: Spark of Rage, Whisper of Desire, Feast, or Slow Drip (if it paid out).|You can’t copy the same one twice in a row."}},
	"pride": {
		"t1": {"key": "hubris", "name": "Hubris", "text": "Use it before you roll. If you outscore the previous player’s last roll, you score 80 more. If not, your roll scores 0."},
		"t2": {"key": "superiority", "name": "Superiority", "text": "Until your next turn, the first player to use an ability on you loses 20 points.|" + FREE_LINE}},
	"gluttony": {
		"t1": {"key": "feast", "name": "Feast", "text": "Destroy your lowest 4,\u00a05,\u00a0or\u00a06 for good. Gain 70 points.|You can’t buy a die this turn, or Feast again next turn."},
		"t2": {"key": "bite", "name": "Voracious Bite", "text": "Steal 20 points from a player, plus a fifth of their lead over you, up to 50 in all.|It’s rounded to the nearest 10. You can’t pick the same player twice in a row. " + FREE_LINE}},
	"sloth": {
		"t1": {"key": "drip", "name": "Slow Drip", "text": "Gain 40 points when your roll scores under 180.|Not in Purgatory."},
		"t2": {"key": "aura", "name": "Lethargic Aura", "text": "Gain 10 points. On their next turn, a player rolls one die twice and keeps the lower.|" + FREE_LINE}},
}

## The cards whose words change at a two-player table (Ben, 2026-11-26; Stage 11c's 2-player column since Stage 11d1).
## With one opponent, "not the same player twice in a row" means not on two of your turns in a row, and Spark of Rage is
## only on Wrath's own turn (Ben's card "Spark only on Wrath's turn (Rec.)", 2026-12-10), where a reroll that lands 1 to 3
## costs nothing (Stage 11d2, Rules.spark_loss).
const TWO := {
	"spark": "On your turn only: the other player rerolls their 6, or their 5. If it lands 1,\u00a02,\u00a0or\u00a03, it scores 0. It is your ability that turn.",
	"strike": "The other player loses 50, or lends you a die for your next 2 turns. They choose. Not two turns in a row. " + TWO_FREE_LINE,
	"deal": "The other player pays you 50, or lends you a die for your next turn. They choose. Not two turns in a row.",
	"charm": "The other player lends you one of their dice for your next turn. Not two turns in a row. Not while they are in Purgatory.",
	"grasp": "Use Spark of Rage, Whisper of Desire, or Feast if the other player used it since your last turn, or Slow Drip if it paid out. Not two turns in a row.",
	"bite": "Steal 20 from the other player, plus a fifth of their lead over you, to the nearest 10. 50 at most. Not two turns in a row. " + TWO_FREE_LINE,
}

## What a card's words say you gain (gold on the card) and what is lost (red), word for word as in INFO
## (ui/table/pages.gd, _sin_runs). tests/ux12_test.gd fails if a phrase is no longer in its card.
const MARKS := {
	"spark": {"lose": ["scores 0", "lose 10 points"]},
	"strike": {"lose": ["lose 50 points"]},
	"tribute": {"gain": ["gain a sixth"]},
	"deal": {"gain": ["pay you 50 points"]},
	"whisper": {"lose": ["costs 50 points"]},
	"hubris": {"gain": ["score 80 more"], "lose": ["scores 0"]},
	"superiority": {"lose": ["loses 20 points"]},
	"feast": {"gain": ["Gain 70 points"]},
	"bite": {"gain": ["Steal 20 points"]},
	"drip": {"gain": ["Gain 40 points"]},
	"aura": {"gain": ["Gain 10 points"]},
}

const PASSIVE := ["tribute", "drip"]                  # always on: never a button
const GRASP_OK := ["spark", "whisper", "feast", "drip"]  # the first abilities Jealous Grasp can copy after Envy's roll


## The ability's card: {key, name, text}, or {} for an unknown key.
static func card(key: String) -> Dictionary:
	for sin in INFO:
		for t in ["t1", "t2"]:
			if INFO[sin][t].key == key:
				return INFO[sin][t]
	return {}


## The card's words at a table of this many players.
static func text(key: String, seats: int) -> String:
	if seats == 2 and TWO.has(key):
		return TWO[key]
	return str(card(key).get("text", ""))


static func ability_name(key: String) -> String:
	return str(card(key).get("name", key))


## The Sin whose ability this is.
static func sin_of(key: String) -> String:
	for sin in INFO:
		if INFO[sin].t1.key == key or INFO[sin].t2.key == key:
			return sin
	return ""


## 1 (the card's first ability, free) or 2 (its second, with a cost).
static func tier(key: String) -> int:
	for sin in INFO:
		if INFO[sin].t2.key == key:
			return 2
	return 1


## What it costs to use (the first ability is free).
static func cost(cfg: Dictionary, key: String) -> int:
	return int(cfg.get(key + "_cost", 0))
