var _g = obj_game;
// The first snail a snake of this PC comes near: a hint (once a game).
if (!variable_global_exists("snail_told") && _g.state == "play")
{
    var _near = false;
    with (obj_player) if (!remote && !hidden && point_distance(x, y, other.x, other.y) < 230) _near = true;
    if (_near) { global.snail_told = true; _g.say_here("SPIKY SNAILS! TONGUE THEM FROM A DISTANCE", 180); }
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
image_speed = 0;
if (_g.state != "play") exit;
// A snake close by (beside it, or coming down from above): spikes out.
var _near = false;
with (obj_player) if (!hidden && abs(x - other.x) < 74 && y > other.y - 190 && y < other.y + 40) _near = true;
if (_near)
{
    if (spike_t == 0) { _g.play_sfx(_g.sfx.snip); _g.burst(x, y - 6, c_white, 4); }
    spike_t = 36;
}
else if (spike_t > 0) spike_t--;
if (spike_t > 0) { image_index = 2; exit; }
// Crawling: towards a snake it sees, otherwise to and fro. It won't crawl off a ledge, into a
// wall or into mud.
crawl++;
var _p = instance_nearest(x, y, obj_player);
var _chase = _p != noone && !_p.hidden && abs(_p.x - x) < 230 && abs(_p.y - y) < 90;
var _dir = _chase ? sign(_p.x - x + 0.1) : facing;
var _ax = x + _dir * (hw + 2);
var _under = tile_at(_ax, y + hh + 6);
var _blocked = is_blocking(tile_at(_ax, y)) || !(is_blocking(_under) || _under == T_ONEWAY) || mud_at(_ax, y + hh + 6);
if (_blocked) { if (!_chase) _dir = -_dir; }
else x += _dir * (((crawl div 20) mod 2 == 0) ? 0.5 : 0.2);
facing = _dir;
image_index = (crawl div 20) mod 2;
