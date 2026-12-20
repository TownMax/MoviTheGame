class_name GameData
extends RefCounted
# TEMPLATE for Phase 5 Part 3 (shop, character select, upgrades).
# Nothing here is wired into gameplay yet: it's the plan, written as data.
# stats are multipliers on the knight's base values (1.0 = same).

const MAX_EQUIPPED_WEAPONS := 3
const HEART_PRICES := [3000, 6000]   # heart containers: up to 2 extra hearts

const HERO_NAMES := {"knight": "Movi", "rogue": "Shadow Rogue", "mage": "Ember Mage", "ranger": "Leaf Ranger"}   # used in films

const CHARACTERS := {
	"knight": {
		"sheet": "res://assets/sprites/knight.png",
		"name": "Movi the Knight",
		"description": "A brave little knight. Starter hero: solid, but the weakest of the crew.",
		"power": "Stomp Squash",
		"power_description": "Land on enemies to squash them and bounce off.",
		"price": 0,
		"hearts": 3, "speed": 1.0, "jump": 1.0,
		"max_level": 3,                       # knight can't grow as far as the others
		"upgrade_costs": [300, 600, 1200],
		"per_level": {"speed": 0.03, "jump": 0.02},
	},
	"rogue": {
		"sheet": "res://assets/sprites/hero_rogue.png",
		"name": "Shadow Rogue",
		"description": "Quick and sneaky. Fragile, but very hard to catch.",
		"power": "Shadow Dash",
		"power_description": "Dash forward and pass through enemies and spikes for a moment.",
		"price": 1000,
		"hearts": 3, "speed": 1.15, "jump": 1.05,
		"max_level": 5,
		"upgrade_costs": [400, 800, 1400, 2000, 3000],
		"per_level": {"speed": 0.04, "jump": 0.03},
	},
	"mage": {
		"sheet": "res://assets/sprites/hero_mage.png",
		"name": "Ember Mage",
		"description": "Slow on foot, but controls the battlefield.",
		"power": "Fire Burst",
		"power_description": "Blast every enemy around you with a ring of fire.",
		"price": 2500,
		"hearts": 4, "speed": 0.95, "jump": 1.0,
		"max_level": 5,
		"upgrade_costs": [500, 1000, 1600, 2400, 3600],
		"per_level": {"speed": 0.03, "jump": 0.03},
	},
	"ranger": {
		"sheet": "res://assets/sprites/hero_ranger.png",
		"name": "Leaf Ranger",
		"description": "An explorer who reaches the secret places no one else can.",
		"power": "Glide",
		"power_description": "Hold jump in the air to float across huge gaps.",
		"price": 4500,
		"hearts": 4, "speed": 1.1, "jump": 1.1,
		"max_level": 5,
		"upgrade_costs": [600, 1200, 1800, 2800, 4000],
		"per_level": {"speed": 0.04, "jump": 0.04},
	},
}

const WEAPONS := {
	"sword": {
		"icon": "res://assets/sprites/icon_sword.png",
		"name": "Sword",
		"description": "Quick slash in front of you. Everyone starts with it.",
		"price": 0, "damage": 1, "cooldown": 0.35,
	},
	"boomerang": {
		"icon": "res://assets/sprites/icon_boomerang.png",
		"name": "Boomerang",
		"description": "Throw it and it comes back - hits on the way out AND back.",
		"price": 600, "damage": 1, "cooldown": 0.8,
	},
	"bow": {
		"icon": "res://assets/sprites/icon_bow.png",
		"name": "Bow",
		"description": "Shoots an arrow across the screen. Great against bats.",
		"price": 900, "damage": 1, "cooldown": 0.6,
	},
	"hammer": {
		"icon": "res://assets/sprites/icon_hammer.png",
		"name": "Hammer",
		"description": "Slow, heavy smash that sends a shockwave along the ground.",
		"price": 1200, "damage": 2, "cooldown": 1.0,
	},
}

# Phase 18: shop prices doubled - collect coins and find the hidden stashes!
# Phase 18b: Zara 1,000 / DZ 2,500 / Lira 4,500 - Lira is the late-game goal.
