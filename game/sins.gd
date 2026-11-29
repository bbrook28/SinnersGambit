## The Sin cards: each Sin's Tier 1 and Tier 2 ability, in the words of docs/step1-rules.md (copied as written).
## The numbers that the rules use are in game/config.gd; what each ability does is in game/rules.gd.
extends RefCounted

const INFO := {
	"wrath": {
		"t1": {"key": "spark", "name": "Spark of Rage", "text": "Pick a player who rolled a 5 or 6. They reroll their 6, or their 5 if they have no 6. On a 1, 2 or 3 it scores nothing and they lose 10. Once a round."},
		"t2": {"key": "strike", "name": "Vengeful Strike", "text": "The player you pick chooses: lose 50, or lend you a die for your next 2 turns. Not the same player twice running."}},
	"greed": {
		"t1": {"key": "vig", "name": "The Vig", "text": "Always on. When another player buys a die, 20 of its price goes to you."},
		"t2": {"key": "deal", "name": "Cut a Deal", "text": "The player you pick chooses: pay you 50, or lend you a die for your next turn. Not the same player twice running."}},
	"lust": {
		"t1": {"key": "whisper", "name": "Whisper of Desire", "text": "Before your roll is scored, pick a player. The best swap is made for you: your lowest die for their highest, unless that would take you to 1000. Not two turns running."},
		"t2": {"key": "allure", "name": "Entangling Allure", "text": "Pick 2 players who both rolled the same number. Each picks one of their dice in secret. If their picks match, you keep one of those dice. If not, they swap them."}},
	"envy": {
		"t1": {"key": "glance", "name": "Green-Eyed Glance", "text": "Before you roll, one of your dice copies the highest die another player shows, and is not rolled. In Purgatory it copies another player's highest 1, 2 or 3, and cannot be used if no one shows one. Not two turns running."},
		"t2": {"key": "grasp", "name": "Jealous Grasp", "text": "Copy Spark of Rage, Whisper of Desire or Feast if another player used it since your last turn, or Slow Drip if it paid out since then. Not the same one twice running."}},
	"pride": {
		"t1": {"key": "hubris", "name": "Hubris", "text": "Declare before you roll. If your roll beats the last roll of the player before you, it scores 80 more. If not, it scores 0. The first roll of the match must beat 50."},
		"t2": {"key": "superiority", "name": "Superiority", "text": "Pay 40 to arm it until your next turn. The first player who uses an ability on you loses 20."}},
	"gluttony": {
		"t1": {"key": "feast", "name": "Feast", "text": "Your lowest 4, 5 or 6 goes to the pot and you gain 90. Not two turns running."},
		"t2": {"key": "bite", "name": "Voracious Bite", "text": "Steal 20 from a player. Not the same player twice running."}},
	"sloth": {
		"t1": {"key": "drip", "name": "Slow Drip", "text": "Always on. When your roll scores under 120 and you are not in Purgatory, gain 40 more."},
		"t2": {"key": "aura", "name": "Lethargic Aura", "text": "On their next turn, the player you pick rolls one of their dice twice and keeps the lower. You gain 10."}},
}

## The cards whose words change at a two-player table (Ben, 2026-11-26). With one opponent, "not the same target twice
## running" means not on two of your turns running, and Entangling Allure is between Lust and the other player.
const TWO := {
	"strike": "The other player chooses: lose 50, or lend you a die for your next 2 turns. Not two turns running.",
	"deal": "The other player chooses: pay you 50, or lend you a die for your next turn. Not two turns running.",
	"allure": "If you and the other player both rolled the same number, you each pick one of your dice in secret. If your picks match, you keep theirs. If not, you swap them.",
	"grasp": "Copy Spark of Rage, Whisper of Desire or Feast if the other player used it since your last turn, or Slow Drip if it paid out since then. Not two turns running.",
	"bite": "Steal 20 from the other player. Not on two turns running.",
}

const PASSIVE :=["vig", "drip"]                       # always on: never a button
const GRASP_OK := ["spark", "whisper", "feast", "drip"]  # the Tier 1 abilities Jealous Grasp can copy after Envy's roll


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


## 1 or 2.
static func tier(key: String) -> int:
	for sin in INFO:
		if INFO[sin].t2.key == key:
			return 2
	return 1


## What it costs to use (Tier 1 is free).
static func cost(cfg: Dictionary, key: String) -> int:
	return int(cfg.get(key + "_cost", 0))
