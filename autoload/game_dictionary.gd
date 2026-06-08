extends Node

const ALPHABET := {
	"A": 1,
	"B": 3,
	"C": 3,
	"D": 2,
	"E": 1,
	"F": 4,
	"G": 2,
	"H": 4,
	"I": 1,
	"J": 8,
	"K": 5,
	"L": 1,
	"M": 3,
	"N": 1,
	"O": 1,
	"P": 3,
	"Q": 10,
	"R": 1,
	"S": 1,
	"T": 1,
	"U": 1,
	"V": 4,
	"W": 4,
	"X": 8,
	"Y": 4,
	"Z": 10
}

var words_by_length := {}
var trie_root := TrieNode.new()

func _enter_tree() -> void:
	calculate_dictionary()

func calculate_dictionary() -> void:
	print("Importing dictionary...")
	words_by_length = {
		1: preload("uid://jg0vgk3wpc").words,
		2: preload("uid://bp5iq2egb3pt1").words,
		3: preload("uid://dbkfs7barqtc7").words,
		4: preload("uid://comnsphu7bwkj").words,
		5: preload("uid://b340u00fudri8").words,
		6: preload("uid://clssd4i3au3sh").words,
		7: preload("uid://ba6yn2iqmsdp8").words,
		8: preload("uid://b0ml7us6sg82w").words,
		9: preload("uid://bo4odqpna1u71").words,
		10: preload("uid://cyaw2w0to7uyf").words,
		11: preload("uid://dya42a6k3nx2m").words,
		12: preload("uid://yr16yvq8nx4n").words,
		13: preload("uid://ccxmgb3aqsskt").words,
		14: preload("uid://b5k75fy7ah5t0").words,
		15: preload("uid://benjnky74cn0").words,
		16: preload("uid://mrlfr0brdnvn").words,
		17: preload("uid://dug82r6dvy1ct").words,
		18: preload("uid://b6rcou8js7423").words,
		19: preload("uid://8bo2h0axfqj6").words,
		20: preload("uid://cmbssv5exobmv").words,
		21: preload("uid://denjkrjvai0te").words,
		22: preload("uid://cfsbnudyok00l").words,
		23: preload("uid://bgr03mugyt6c5").words,
		24: preload("uid://jjs22gtwbcsf").words,
		25: preload("uid://cptt4ahamsagg").words,
		26: PackedStringArray([]),
		27: preload("uid://quqw6yyikfnv").words,
	}
	print("Adding custom words...")
	for length in Settings.custom_words_by_length.keys():
		words_by_length[length].append_array(Settings.custom_words_by_length[length])
	print("Finished importing dictionary")
	print("Creating trie...")
	for word_list in words_by_length.values():
		add_to_trie(trie_root, word_list)
	print("Finished creating trie")

func add_to_trie(root: TrieNode, words: PackedStringArray):
	for word in words:
		var node = root
		for c in word:
			if not node.children.has(c):
				node.children[c] = TrieNode.new()
			node = node.children[c]
		node.is_end = true

func is_valid_word(word: String) -> bool:
	word = word.to_lower()
	var word_length = word.length()
	if word_length < 3:
		return false
	else:
		if not words_by_length[word_length].has(word):
			return false
	return true

func calculate_points(word: String) -> int:
	var base = 0
	for letter in word:
		base += ALPHABET[letter]
	var score = base * max(1, word.length() - 2)
	return score
