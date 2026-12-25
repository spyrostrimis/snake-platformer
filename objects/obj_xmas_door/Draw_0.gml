/// The exit, with the phrase so far above it like a sign (and the space between its words).
draw_self();
var _g = obj_game;
var _word = xmas_shown_word(_g.word);
var _sign = "";
for (var _i = 1; _i <= string_length(_word); _i++)
{
    var _ch = string_char_at(_word, _i);
    _sign += (_ch == " " || letter_is_guessed(_g.guessed, _ch)) ? _ch : "-";
}
if (open) xmas_rainbow_text(x, y - 94, _sign, 0.42);
else hud_text(x, y - 92, _sign, 0.42, fa_center);
hud_text(x, y - 76, open ? "OPEN!" : "EXIT", 0.32, fa_center);
