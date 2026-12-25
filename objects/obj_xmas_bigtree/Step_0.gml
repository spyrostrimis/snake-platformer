var _g = obj_game;
if (_g.state != "play" || !_g.xmas.playing) exit;
// Each ornament rolls down the branches to its place, with a few little bounces.
for (var _i = 0; _i < array_length(got); _i++)
{
    var _o = got[_i];
    if (_o.t >= 60) continue;
    _o.t++;
    var _q = _o.t / 60;
    var _e = 1 - power(1 - _q, 3);
    _o.dx = lerp(_o.x0, places[_o.place][0] * tw / 2, _e);
    _o.dy = lerp(_o.y0, -places[_o.place][1] * th, _e) - abs(sin(_q * pi * 3)) * 9 * (1 - _q);
    if (_o.t mod 3 == 0) part_particles_create_colour(_g.ps, x + _o.dx, y + _o.dy + 12, _g.pt_spark, make_colour_rgb(255, 230, 140), 1);
    if (_o.t == 60) { _g.burst(x + _o.dx, y + _o.dy + 12, make_colour_rgb(255, 230, 140), 10); xmas_sfx("jingle"); }
}
if (done || net_mirror() || !instance_exists(obj_xmas_skyzone)) exit;
var _z = obj_xmas_skyzone;
var _here = false;
with (obj_player) if (x > _z.x - 60 && x < _z.x2 + 60) _here = true;
if (!_here) exit;
// Three wyverns, each at its own height (one that lost its ornament comes back with another);
// for the last ornament, only two.
var _most = (array_length(got) >= TREE_NEEDS - 1) ? 2 : 3;
var _there = 0;
with (obj_xmas_wyvern) if (!flee) _there++;
if (_there > _most)
{
    var _far = noone;
    with (obj_xmas_wyvern) if (!flee && (_far == noone || abs(x - other.x) > abs(_far.x - other.x))) _far = id;
    with (_far) fly_off(["THIS IS GETTING SILLY!", "I'M OUT OF HERE!"]);
}
if (instance_number(obj_xmas_wyvern) >= _most || --spawn_t > 0) exit;
spawn_t = 50;
var _lane = 0;
for (var _i = 0; _i < 3; _i++)
{
    var _free = true;
    with (obj_xmas_wyvern) if (lane == _i) _free = false;
    if (_free) { _lane = _i; break; }
}
// Its ornament: a colour the tree doesn't have yet (nor another wyvern, if possible).
var _col = 0, _best = 99;
for (var _i = 0; _i < 5; _i++)
{
    var _used = random(0.5);
    for (var _k = 0; _k < array_length(got); _k++) if (got[_k].col == _i) _used += 4;
    with (obj_xmas_wyvern) if (!flee && col == _i) _used += 1;
    if (_used < _best) { _best = _used; _col = _i; }
}
var _dir = choose(-1, 1);
xmas_make((_dir > 0) ? _z.x - 90 : _z.x2 + 90, _z.floor_y - 244 - _lane * 33, obj_xmas_wyvern, { dir: _dir, lane: _lane, col: _col });
