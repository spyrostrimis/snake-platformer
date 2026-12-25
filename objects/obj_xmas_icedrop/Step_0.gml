var _g = obj_game;
if (_g.state != "play") exit;
if (t < 0) { t++; exit; }
if (t == 0)
{
    if (net_mirror()) exit;
    var _near = false;
    with (obj_player) if (abs(x + vx * 46 - other.x) < 34 && y > other.y && y - other.y < 330) _near = true;
    if (_near) shiver();
    exit;
}
if (++t < 18) exit;
t = -260;
if (net_mirror()) exit;
var _h = instance_create_layer(x, y, "Instances", obj_hazard);
_h.sprite_index = spr_xmas_icicle;
_h.spin = false;
_h.image_angle = 0;
_h.vy = 1;
_h.grav = 0.35;
_h.net_id = _g.net_next_id++;
