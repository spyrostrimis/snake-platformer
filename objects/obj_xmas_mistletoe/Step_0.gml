var _g = obj_game;
if (_g.state != "play" || kissed || array_length(_g.pl) < 2) exit;
var _n = 0, _mx = 0, _my = 0;
with (obj_player) if (abs(x - other.x) < 46 && y > other.y && y - other.y < 170) { _n++; _mx += x / 2; _my += y / 2; }
near_t = (_n == 2) ? near_t + 1 : 0;
if (near_t < 24) exit;
kissed = true;
xmas_sfx("kiss");
_g.play_sfx(_g.sfx.right);
for (var _k = 0; _k < 2; _k++)
{
    _g.pl[_k].hearts = min(5, _g.pl[_k].hearts + 1);
    _g.add_score(1000, _mx - 30 + _k * 60, _my - 40, _g.pl[_k]);
}
_g.burst(_mx, _my - 10, make_colour_rgb(255, 90, 150), 40);
_g.say(choose("SMOOCH! A HEART FOR EACH!", "MWAH! A HEART FOR EACH!", "SSSSMOOCH! A HEART FOR EACH!"), 130);
