// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
var _s = obj_game.state;
if (_s != "play" && _s != "title" && _s != "credits") exit;
t++;
if (rest_t > 0) rest_t--;
var _gx = home_x + sin(t * 0.018) * 70, _gy = home_y + sin(t * 0.07) * 12;
if (swoop_t > 0)
{
    swoop_t--;
    _gx = swoop_x;
    _gy = (swoop_t > 35) ? swoop_y : home_y;
}
else if (rest_t == 0)
{
    var _p = instance_nearest(x, y, obj_player);
    if (_p != noone && abs(_p.x - x) < 100 && _p.y > y && _p.y - y < 170)
    {
        swoop_t = 90;
        rest_t = 230;
        swoop_x = _p.x;
        swoop_y = _p.y - 6;
        xmas_world_sfx(obj_game.sfx.flap);
    }
}
var _nx = x + clamp((_gx - x) * 0.05, -3.4, 3.4);
if (abs(_nx - x) > 0.2) facing = sign(_nx - x);
x = _nx;
y += clamp((_gy - y) * 0.06, -3.4, 3.4);
