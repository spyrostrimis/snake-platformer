// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror())
{
    on_ground = abs(net_ty - y) < 1.5;
    mirror_step();
    exit;
}
event_inherited();
var _s = obj_game.state;
if (_s != "play" && _s != "title" && _s != "credits") exit;
if (on_ground && irandom(110) == 0) vy = -6.5;
vx = facing * walk_speed;
vy = min(vy + 0.4, 8);
entity_move();
if (hit_wall != 0) facing = -hit_wall;
if (on_ground)
{
    var _t = tile_at(x + facing * (hw + 2), y + hh + 6);
    if (!is_blocking(_t) && _t != T_ONEWAY) facing = -facing;
}
