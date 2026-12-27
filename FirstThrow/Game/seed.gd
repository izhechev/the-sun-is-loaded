extends RefCounted
# The eight letters a run grows from. The same letters deal the same days again.
const LETTERS := "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"   # no I, O, 0 or 1, which are easy to mix up
const LENGTH := 8

static func fresh() -> String:
	var text := ""
	for i in LENGTH:
		text += LETTERS[randi()%LETTERS.length()]
	return text

# What somebody typed, without spaces and small letters. Empty if it can't be a seed.
static func tidy(words: String) -> String:
	var text := ""
	for letter in words.to_upper():
		if letter in LETTERS:
			text += letter
		elif letter not in " -":
			return ""
	return text if text.length() == LENGTH else ""

static func pretty(text: String) -> String:
	return text.left(4)+" "+text.right(4) if text else ""

# The dice for one day of a run.
static func dice(text: String, day: int) -> RandomNumberGenerator:
	var number := 0
	for letter in text:
		number = number*32+LETTERS.find(letter)
	var rng := RandomNumberGenerator.new()
	rng.seed = number*1000003+day*7919
	return rng

static func pick(rng: RandomNumberGenerator, from: Array) -> Variant:
	return from[rng.randi_range(0,from.size()-1)]

static func shuffle(rng: RandomNumberGenerator, from: Array) -> Array:
	var deck := from.duplicate()
	for i in range(deck.size()-1,0,-1):
		var j := rng.randi_range(0,i)
		var card: Variant = deck[i]
		deck[i] = deck[j]
		deck[j] = card
	return deck
