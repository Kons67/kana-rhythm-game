extends Node

enum KanaStyle { HIRAGANA, ROMAJI, BOTH }
enum LyricStyle { HIRAGANA, ROMAJI, BOTH, TRANSLATION }
signal kana_style_changed
signal lyric_style_changed

var kana_style = KanaStyle:
	set(value):
		kana_style = value
		kana_style_changed.emit()
		print(kana_style)

var lyric_style = LyricStyle:
	set(value):
		lyric_style = value
		lyric_style_changed.emit()
		print(lyric_style)

# big dictionary incoming
# no line of doom this time
const ROMAJITRANSLATION := {
	"あ": "a", "い": "i", "う": "u", "え": "e", "お": "o", 
	"か": "ka", "き": "ki", "く": "ku", "け": "ke", "こ": "ko", 
	"さ": "sa", "し": "shi", "す": "su", "せ": "se", "そ": "so", 
	"な": "na", "に": "ni", "ぬ": "nu", "ね": "ne", "の": "no", 
	"ま": "ma", "み": "mi", "む": "mu", "め": "me", "も": "mo", 
	"ら": "ra", "り": "ri", "る": "ru", "れ": "re", "ろ": "ro", 
	"た": "ta", "ち": "chi", "つ": "tsu", "て": "te", "と": "to", 
	"は": "ha", "ひ": "hi", "ふ": "fu", "へ": "he", "ほ": "ho", 
	"や": "ya", "ゆ": "yu", "よ": "yo", 
	"わ": "wa", "を": "wo", "ん": "n", 
	"が": "ga", "ぎ": "gi", "ぐ": "gu", "げ": "ge", "ご": "go", 
	"ざ": "za", "じ": "ji", "ず": "zu", "ぜ": "ze", "ぞ": "zo", 
	"だ": "da", "ぢ": "di", "づ": "zu", "で": "de", "ど": "do", 
	"ば": "ba", "び": "bi", "ぶ": "bu", "べ": "be", "ぼ": "bo", 
	"ぱ": "pa", "ぴ": "pi", "ぷ": "pu", "ぺ": "pe", "ぽ": "po", 
#	i dont think these are currently used
	"ゃ": "ya", "ゅ": "yu", "ょ": "yo", "っ": "tsu", 
	"ぁ": "a", "ぃ": "i", "ぅ": "u", "ぇ": "e", "ぉ": "o",
}
