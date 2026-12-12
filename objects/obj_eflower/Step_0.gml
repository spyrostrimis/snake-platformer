var _g = obj_game;
// The first ember flower a snake of this PC comes near: a warning (once a game).
if (!variable_global_exists("flower_told") && _g.state == "play")
{
    var _near = false;
    with (obj_player) if (!remote && !hidden && point_distance(x, y, other.x, other.y) < 220) _near = true;
    if (_near) { global.flower_told = true; _g.say_here("WHAT A PRETTY FLOWER... DON'T GET TOO CLOSE!", 180); }
}
// Her slap: its first frames knock this PC's snakes on the side she faces flying.
if (floor(image_index) == 3) slap_t++; else slap_t = 0;
if (_g.state == "play" && slap_t > 0 && slap_t <= 6)
{
    var _me = id;
    with (obj_player) if (!remote && !hidden && invuln == 0 && sign(x - _me.x) == _me.facing && abs(x - _me.x) < 76 && abs(y - _me.y) < 40)
    {
        take_hit(_me.facing);
        vx = _me.facing * 7;
        vy = -6;
        _g.play_sfx(_g.sfx.smash);
        _g.burst(x, y, c_white, 8);
    }
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
image_speed = 0;
if (_g.state != "play") exit;
sway += 1;
timer--;
var _p = instance_nearest(x, y, obj_player);
var _close = _p != noone && !_p.hidden && abs(_p.x - x) < 84 && abs(_p.y - y) < 60;
switch (state)
{
    case "calm":
        image_index = ((sway div 40) mod 2);
        if (_close) { state = "angry"; timer = 22; facing = sign(_p.x - x + 0.1); _g.play_sfx(_g.sfx.growl); }
        break;
    case "angry":
        // Red in the face, shaking: the warning.
        image_index = 2;
        if (_p != noone) facing = sign(_p.x - x + 0.1);
        if (timer <= 0) { state = "slap"; timer = 14; _g.play_sfx(_g.sfx.throw_); }
        break;
    case "slap":
        image_index = 3;
        if (timer <= 0) { state = "cool"; timer = 40; }
        break;
    case "cool":
        // Still cross: again if the snake stays, calm again once it's gone.
        image_index = 2;
        if (timer <= 0) { if (_close) { state = "angry"; timer = 16; } else if (_p == noone || abs(_p.x - x) > 130 || abs(_p.y - y) > 80) state = "calm"; }
        break;
}
