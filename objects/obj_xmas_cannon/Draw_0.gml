var _g = obj_game;
var _px = x - lengthdir_x(kick, aim), _py = y - 40 - lengthdir_y(kick, aim);
draw_sprite_ext(spr_xmas_barrel, 0, _px, _py, 1, (aim > 90) ? -1 : 1, aim, c_white, 1);
draw_sprite(sprite_index, 0, x, y);
if (_g.state != "play" && _g.state != "paused") exit;
if (!instance_exists(gunner))
{
    if (instance_exists(obj_xmas_bigtree) && obj_xmas_bigtree.done) exit;
    var _near = noone;
    with (obj_player) if (!remote && abs(x - other.x) < 60 && abs(y - other.y) < 70) _near = id;
    if (_near != noone) speech_bubble(x, y - 92, act_text(xmas_keys(_near), "tongue") + ": CLIMB ON", make_colour_rgb(30, 110, 60));
    exit;
}
// The meter, under it, and where the shot will go (the first part of its way).
var _lv = charge / CANNON_FULL * 3;
var _cols = [make_colour_rgb(255, 230, 90), make_colour_rgb(255, 160, 40), make_colour_rgb(255, 70, 60)];
draw_set_colour(make_colour_rgb(20, 16, 40));
draw_roundrect(x - 51, y + 6, x + 51, y + 20, false);
for (var _i = 0; _i < 3; _i++)
{
    var _k = clamp(_lv - _i, 0, 1);
    if (_k <= 0) break;
    draw_set_colour(_cols[_i]);
    draw_rectangle(x - 48 + _i * 32, y + 9, x - 48 + _i * 32 + 30 * _k, y + 17, false);
}
// The next snowball on its way in: a thin icy line that fills up.
if (wait > 0)
{
    draw_set_colour(make_colour_rgb(150, 210, 255));
    draw_rectangle(x - 48, y + 12, x - 48 + 94 * (1 - wait / CANNON_WAIT), y + 14, false);
}
draw_set_colour(c_white);
draw_roundrect(x - 51, y + 6, x + 51, y + 20, true);
var _m = muzzle(), _sp = shot_speed(charge);
var _x = _m[0], _y = _m[1], _vx = lengthdir_x(_sp, aim), _vy = lengthdir_y(_sp, aim);
for (var _i = 1; _i <= 26; _i++)
{
    _vy += CANNON_GRAVITY;
    _x += _vx;
    _y += _vy;
    if (_i mod 3 != 0) continue;
    draw_set_alpha(1 - _i / 32);
    draw_circle(_x, _y, 3, false);
}
draw_set_alpha(1);
