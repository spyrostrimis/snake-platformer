var _g = obj_game;
if (_g.state != "play") exit;
if (hint_t > 0) hint_t--;
if (opened)
{
    if (++open_t == 150) with (obj_xmas_portal) appear();
    if (open_t mod 6 == 0) part_particles_create_colour(_g.ps, x + random_range(-36, 36), y - 60, _g.pt_spark, make_colour_hsv(irandom(255), 140, 255), 1);
    exit;
}
if (net_mirror()) exit;         // (online, the host sees who opens it)
var _by = noone;
with (obj_player) if (abs(x - other.x) < 46 && abs(y - (other.y - 40)) < 56) _by = id;
if (_by == noone) exit;
if (locked)
{
    if (hint_t == 0) { hint_t = 170; _g.say("IT'S FROZEN SHUT! BEAT SIR MELTSALOT FIRST!", 130, _by.stats); }
    exit;
}
open_up(_by);
