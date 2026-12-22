/// Hangman rules for Snake / Hangman.
/// They read only their arguments, never the game object (words_load and words_save also use
/// WORDS_FILE).
/// A round is a hidden word plus the string of letters eaten so far.

#macro MAX_MISSES 5             // wrong letters that fill the miss bar, in every level
#macro LONG_WORD 7              // words this long get help with wrong letters in a row (word_is_long)

#macro WRONG_ROW_MAX 3          // wrong letters in a row before the wrong ones fade (see word_streak_full)
#macro WRONG_ROW_ODDS 30        // 1 level with a long word in this many may be laid out with 3 wrong letters in a row
#macro WORDS_FILE "words.ini"   // the words this PC has unlocked

/// The words a round can hide, from easy to hard: the levels go through these groups in order
/// (word_tier_for_level). All uppercase A-Z, 3 to 8 different letters (a level has 10 spots
/// for letters, and its boss holds one more), at most 10 long (the sign at the top).
function word_tiers()
{
    static _tiers = [
        { name: "EASY", words: [
            "DOOR", "ROBOT", "RIVER", "TIGER", "HOUSE", "BREAD",
            "PLANT", "SNAKE", "HORSE", "CLOUD", "BEACH", "TRAIN",
            "APPLE", "LEMON", "PIZZA", "MOUSE", "SHEEP", "CHAIR",
            "TABLE", "WATER", "SMILE", "MUSIC", "GHOST", "STORM",
            "CAKE", "FROG", "FISH", "STAR", "BIRD", "HONEY"
        ] },
        { name: "MEDIUM", words: [
            "PLANET", "GARDEN", "WINDOW", "PUZZLE", "CASTLE", "JUNGLE",
            "ROCKET", "MIRROR", "PENCIL", "BRIDGE", "WIZARD", "COFFEE",
            "VIOLIN", "SHADOW", "KITTEN", "ISLAND", "MONKEY", "DRAGON",
            "CANDLE", "PIRATE", "TURTLE", "FOREST", "SPIDER", "MARKET",
            "SILVER", "WINTER", "BUTTON", "HAMMER", "PARROT", "BASKET"
        ] },
        { name: "HARD", words: [
            "LANTERN", "THUNDER", "DOLPHIN", "VOLCANO", "PYRAMID", "COMPASS",
            "TREASURE", "CRYSTAL", "BLANKET", "CAPTAIN", "PENGUIN", "OCTOPUS",
            "TORNADO", "MYSTERY", "JOURNEY", "KITCHEN", "WHISPER", "FEATHER",
            "DIAMOND", "GIRAFFE", "HARVEST", "LIBRARY", "MACHINE", "NECKLACE",
            "PUMPKIN", "SCORPION", "SQUIRREL", "UMBRELLA", "VAMPIRE", "ELEPHANT"
        ] },
        { name: "EXPERT", words: [
            "CROCODILE", "ALLIGATOR", "SKELETON", "MOSQUITO", "AVALANCHE", "HURRICANE",
            "BUTTERFLY", "PINEAPPLE", "TELESCOPE", "ASTRONAUT", "ORCHESTRA", "CHAMELEON",
            "PORCUPINE", "LABORATORY", "PARACHUTE", "ARCHITECT", "SILHOUETTE", "LIEUTENANT",
            "RHINOCEROS", "WILDERNESS", "XYLOPHONE", "SYMPHONY", "RHYTHM", "KNOWLEDGE",
            "STALACTITE", "WATERFALL", "MASQUERADE", "CHRYSALIS", "BOOMERANG", "PHOENIX"
        ] },
    ];
    return _tiers;
}

/// Every word, easy to hard.
function game_word_list()
{
    var _all = [];
    var _tiers = word_tiers();
    for (var _i = 0; _i < array_length(_tiers); _i++) _all = array_concat(_all, _tiers[_i].words);
    return _all;
}

/// The group of words level _level (0 = the first) of _levels takes its word from.
function word_tier_for_level(_level, _levels)
{
    var _n = array_length(word_tiers());
    return clamp(floor(_level * _n / max(1, _levels)), 0, _n - 1);
}

/// A random word for a level of group _tier that isn't in _used (a struct with a true for each
/// word already unlocked) nor _last. When the group has none left it looks in the next harder
/// ones, then in the easier ones. Returns "" when every word is used.
function word_pick(_tier, _used, _last)
{
    var _tiers = word_tiers();
    var _n = array_length(_tiers);
    var _order = [];
    for (var _i = _tier; _i < _n; _i++) array_push(_order, _i);
    for (var _i = _tier - 1; _i >= 0; _i--) array_push(_order, _i);
    var _spare = "";        // _last, if it turns out to be the only one left
    for (var _i = 0; _i < _n; _i++)
    {
        var _words = _tiers[_order[_i]].words;
        var _free = [];
        for (var _k = 0; _k < array_length(_words); _k++)
        {
            if (variable_struct_exists(_used, _words[_k])) continue;
            if (_words[_k] == _last) _spare = _last;
            else array_push(_free, _words[_k]);
        }
        if (array_length(_free) > 0) return _free[irandom(array_length(_free) - 1)];
    }
    return _spare;
}

/// The unlocked words saved on this PC, as a struct with a true for each.
function words_load()
{
    var _got = {};
    var _all = game_word_list();
    ini_open(WORDS_FILE);
    for (var _i = 0; _i < array_length(_all); _i++) if (ini_read_real("words", _all[_i], 0) != 0) _got[$ _all[_i]] = true;
    ini_close();
    return _got;
}

/// Saves _word as unlocked.
function words_save(_word)
{
    ini_open(WORDS_FILE);
    ini_write_real("words", _word, 1);
    ini_close();
}

/// Unlocked words as a short text to send online: a 0 or 1 for each word of game_word_list.
function words_to_bits(_got)
{
    var _bits = "";
    var _all = game_word_list();
    for (var _i = 0; _i < array_length(_all); _i++) _bits += variable_struct_exists(_got, _all[_i]) ? "1" : "0";
    return _bits;
}

/// The other way round.
function words_from_bits(_bits)
{
    var _got = {};
    var _all = game_word_list();
    for (var _i = 0; _i < array_length(_all); _i++) if (string_char_at(_bits, _i + 1) == "1") _got[$ _all[_i]] = true;
    return _got;
}

/// How many wrong letters were eaten since the last right one.
function word_wrong_streak(_word, _guessed)
{
    var _run = 0;
    for (var _i = string_length(_guessed); _i > 0; _i--)
    {
        if (word_has_letter(_word, string_char_at(_guessed, _i))) break;
        _run++;
    }
    return _run;
}

/// True for a long word: its right letters are spread along the level, and the wrong ones fade
/// after WRONG_ROW_MAX in a row. A short word's letters are just shuffled, but there are fewer
/// wrong ones (word_max_wrong).
function word_is_long(_word)
{
    return string_length(_word) >= LONG_WORD;
}

/// True (long words only) after WRONG_ROW_MAX wrong letters in a row: until a right one is eaten, the wrong
/// letters can't be taken (obj_letter fades them).
function word_streak_full(_word, _guessed)
{
    return word_is_long(_word) && word_wrong_streak(_word, _guessed) >= WRONG_ROW_MAX;
}

/// The most wrong letters a level hides with _word. A short word needs few of the level's letter
/// spots, and wrong letters in all the others would make the easy words the hardest: up to 5
/// letters, there are too few wrong ones to fill the miss bar; with 6, just enough. A long word
/// fills every spot.
function word_max_wrong(_word)
{
    if (word_is_long(_word)) return 26;
    return (string_length(_word) <= 5) ? MAX_MISSES - 1 : MAX_MISSES;
}

/// The order of right (true) and wrong (false) letters along the way through a level with a
/// long word: never more than 2 wrong ones in a row, or once 3 if _three is true (as long as
/// _wrong is at most 2 * (_right + 1): a word with 5 different letters or more always fits).
function word_layout(_right, _wrong, _three)
{
    // The wrong letters go one by one into random gaps before, between and after the right ones.
    var _gaps = array_create(_right + 1, 0);
    if (_three && _wrong >= 3) { _gaps[irandom(_right)] = 3; _wrong -= 3; }
    repeat (_wrong)
    {
        var _open = [];
        for (var _i = 0; _i <= _right; _i++) if (_gaps[_i] < 2) array_push(_open, _i);
        if (array_length(_open) == 0) _gaps[irandom(_right)]++;
        else _gaps[_open[irandom(array_length(_open) - 1)]]++;
    }
    var _out = [];
    for (var _i = 0; _i <= _right; _i++)
    {
        repeat (_gaps[_i]) array_push(_out, false);
        if (_i < _right) array_push(_out, true);
    }
    return _out;
}

/// True if _letter (one uppercase character) appears in _word.
function word_has_letter(_word, _letter)
{
    return string_pos(_letter, _word) > 0;
}

/// How many times _letter appears in _word.
function word_count_letter(_word, _letter)
{
    return string_count(_letter, _word);
}

/// True if _letter is among the letters already eaten.
function letter_is_guessed(_guessed, _letter)
{
    return string_pos(_letter, _guessed) > 0;
}

/// True once every letter of _word has been eaten.
function word_is_solved(_word, _guessed)
{
    var _n = string_length(_word);
    for (var _i = 1; _i <= _n; _i++)
    {
        if (!letter_is_guessed(_guessed, string_char_at(_word, _i))) return false;
    }
    return true;
}

/// Misses so far: eaten letters that are not in the word.
function word_miss_count(_word, _guessed)
{
    var _misses = 0;
    var _n = string_length(_guessed);
    for (var _i = 1; _i <= _n; _i++)
    {
        if (!word_has_letter(_word, string_char_at(_guessed, _i))) _misses++;
    }
    return _misses;
}

/// The distinct letters of _word not yet eaten, as an array of one-letter strings.
function word_hidden_letters(_word, _guessed)
{
    var _seen = "";
    var _hidden = [];
    var _n = string_length(_word);
    for (var _i = 1; _i <= _n; _i++)
    {
        var _ch = string_char_at(_word, _i);
        if (letter_is_guessed(_guessed, _ch) || string_pos(_ch, _seen) > 0) continue;
        _seen += _ch;
        array_push(_hidden, _ch);
    }
    return _hidden;
}
