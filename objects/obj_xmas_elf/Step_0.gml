// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
image_index = 0;
image_speed = 0;
var _g = obj_game;
if (_g.state != "play" && _g.state != "title" && _g.state != "credits") exit;
vx = 0;
vy = min(vy + 0.4, 8);
entity_move();
var _p = instance_nearest(x, y, obj_player);
if (_p == noone || abs(_p.x - x) > 330 || abs(_p.y - y) > 170) { throw_t = max(throw_t, 45); exit; }
facing = (_p.x > x) ? 1 : -1;
throw_t--;
if (throw_t < 28) image_index = 1;
if (throw_t <= 0) throw_t = 115 + irandom(40);
if (throw_t > 100) image_index = 2;
if (throw_t == 1)
{
    // An easy lob, down onto where the snake is now.
    var _time = 50, _grav = 0.2;
    var _h = instance_create_layer(x + facing * 14, y - 14, "Instances", obj_hazard);
    _h.sprite_index = spr_xmas_snowball;
    _h.net_id = _g.net_next_id++;
    _h.grav = _grav;
    _h.vx = clamp((_p.x - _h.x) / _time, -6, 6);
    _h.vy = clamp((_p.y - _h.y - 0.5 * _grav * _time * _time) / _time, -9, 2);
    xmas_world_sfx(_g.sfx.throw_);
}
