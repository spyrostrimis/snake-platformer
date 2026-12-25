var _g = obj_game;
if (_g.state != "play" || !_g.xmas.playing || done || !instance_exists(obj_xmas_skyzone)) exit;
var _z = obj_xmas_skyzone;
var _here = false;
with (obj_player) if (x > _z.x - 60 && x < _z.x2 + 60) _here = true;
if (!_here) exit;
// Three wyverns at a time, each at its own height, until the tree has all its ornaments.
if (instance_number(obj_xmas_wyvern) >= 3 || --spawn_t > 0) exit;
spawn_t = 80;
var _lane = 0;
for (var _i = 0; _i < 3; _i++)
{
    var _free = true;
    with (obj_xmas_wyvern) if (lane == _i) _free = false;
    if (_free) { _lane = _i; break; }
}
var _dir = choose(-1, 1);
xmas_make((_dir > 0) ? _z.x - 90 : _z.x2 + 90, _z.floor_y - 244 - _lane * 33, obj_xmas_wyvern, { dir: _dir, lane: _lane, col: next_col });
next_col = (next_col + 1) mod 5;
