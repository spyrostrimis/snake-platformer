var _g = obj_game;
// The first ember flower a snake of this PC comes near: a warning (once a game).
if (!variable_global_exists("flower_told") && _g.state == "play")
{
    var _near = false;
    with (obj_player) if (!remote && !hidden && other.near_trigger(id, 60)) _near = true;
    if (_near) { global.flower_told = true; _g.say_here("SHE HATES BEING RUSHED... STOP WHEN SHE REDDENS!", 200); }
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
image_speed = 0;
if (_g.state != "play") exit;
sway += 1;
timer--;

// Her anger: the snake coming at her fastest counts.
var _rush = 0;
var _who = noone;
with (obj_player)
{
    if (hidden || !other.near_trigger(id)) continue;
    var _c = other.closing_speed(id);
    if (_who == noone || _c > _rush) { _who = id; _rush = max(0, _c); }
}
// (3.3 is a walk. Slower than a crawl counts as standing still.)
if (_rush > 0.5) anger = min(1, anger + _rush / 3.3 / max(1, anger_time));
else anger = max(0, anger - 1 / max(1, calm_time));

var _pose = 2;
switch (state)
{
    case "calm":
        _pose = (sway div 40) mod 2;
        if (anger >= 1)
        {
            state = "angry";
            timer = warn_time;
            _pose = 2;
            _g.play_sfx(_g.sfx.growl);
        }
        break;
    case "angry":
        // Red in the face, shaking: the warning. A snake that keeps coming cuts it short (the
        // faster, the shorter), so she throws before it's close enough to lash her.
        if (_who != noone) facing = sign(_who.x - x + 0.1);
        timer -= _rush / 3.3 * 2;
        if (anger < 0.5) state = "calm";
        else if (timer <= 0)
        {
            state = "throw";
            timer = 14;
            _pose = 3;
            _g.play_sfx(_g.sfx.throw_);
            _g.burst(x + art_dx, y + art_dy - 38, make_colour_rgb(255, 200, 70), 10);
            var _n = side_n;
            var _v = side_speed;
            // To the sides: the first grain low, at a snake's height; the next ones lobbed
            // faster and higher.
            for (var _i = 0; _i < _n; _i++)
            {
                var _up = (_i == 0) ? 0.3 : -_i;
                var _fall = (_i == 0) ? 0.02 : 0.05;
                throw_pollen(_v * (1 + _i * 0.35), _up, _fall);
                throw_pollen(-_v * (1 + _i * 0.35), _up, _fall);
            }
            // Overhead: a fan, straight up in the middle.
            _n = up_n;
            _v = up_speed;
            for (var _i = 0; _i < _n; _i++) throw_pollen((_i - (_n - 1) / 2) * 1.1, -_v, 0.14);
        }
        break;
    case "throw":
        _pose = 3;
        if (timer <= 0) { state = "cool"; timer = rest_time; }
        break;
    case "cool":
        // Still cross: again if the snake keeps coming, calm once it has stopped a while.
        if (anger < 0.5) state = "calm";
        else if (timer <= 0) { state = "angry"; timer = warn_time; }
        break;
}
image_index = _pose + 4 * round(anger * 20);
