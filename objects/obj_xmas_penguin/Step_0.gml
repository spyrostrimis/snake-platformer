// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); slide_t = (image_index == 2) ? 10 : 0; exit; }
event_inherited();
image_speed = 0;
var _s = obj_game.state;
if (_s != "play" && _s != "title" && _s != "credits") exit;
if (rest_t > 0) rest_t--;
if (slide_t > 0) slide_t--;
else if (rest_t == 0 && on_ground)
{
    var _p = instance_nearest(x, y, obj_player);
    if (_p != noone && abs(_p.x - x) < 210 && abs(_p.y - y) < 60)
    {
        facing = (_p.x > x) ? 1 : -1;
        slide_t = 70;
        rest_t = 190;
        vy = -3;
        xmas_world_sfx(obj_game.xmas.sfx.whizz);
    }
}
image_index = (slide_t > 0) ? 2 : 0;
vx = facing * ((slide_t > 0) ? 4.2 * min(1, slide_t / 25) : 0.7);
vy = min(vy + 0.4, 8);
entity_move();
if (hit_wall != 0) facing = -hit_wall;
if (on_ground)
{
    var _t = tile_at(x + facing * (hw + 2), y + hh + 6);
    if (!is_blocking(_t) && _t != T_ONEWAY) facing = -facing;
}
