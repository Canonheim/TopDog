extends RefCounted
## One instance per viewer. No preferences, raw chat or blocked accounts are
## sent to other players. The Steam callback is installed only after init.
var steam_filter: Callable
var _fallback: RegEx

# Small English fallback for unavailable dictionaries / offline testing. Whole
# words only ("classic", "pass", "Scunthorpe" and "Dickinson" are fine).
const WORDS := [
	"fuck", "fucks", "fucker", "fuckers", "fucked", "fucking", "motherfucker", "motherfuckers",
	"shit", "shits", "shitty", "bullshit", "asshole", "assholes", "bitch", "bitches", "bastard",
	"cunt", "dick", "dicks", "pussy", "cock", "faggot", "faggots", "nigger", "niggers", "nigga", "niggas",
]
const LETTERS := {"a":"[a@4]", "e":"[e3]", "i":"[i1!|]", "o":"[o0]", "s":"[s$5]", "t":"[t7]"}
const GAP := "[ ._*/~\\-\\x{200C}\\x{200D}]*+"


func apply(text: String, context: int, source: int) -> String:
	if text.is_empty():
		return ""
	if steam_filter.is_valid():
		return steam_filter.call(context, source, text)
	if _fallback == null:
		var patterns := PackedStringArray()
		for word: String in WORDS:
			var letters := PackedStringArray()
			for ch in word:
				letters.append(LETTERS.get(ch, ch) + "+")
			patterns.append(GAP.join(letters))
		_fallback = RegEx.create_from_string("(?i)(?<![\\p{L}\\p{N}])(?:" + "|".join(patterns) + ")(?![\\p{L}\\p{N}])")
	return _fallback.sub(text, "****", true)
