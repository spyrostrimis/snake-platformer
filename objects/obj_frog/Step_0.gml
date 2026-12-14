var _g = obj_game;
if (!variable_global_exists("frog_told") && _g.state == "play")
{
    var _near = false;
    with (obj_player) if (!remote && !hidden && point_distance(x, y, other.x, other.y) < 240) _near = true;
    if (_near) { global.frog_told = true; _g.say_here("FROGS HIDE IN THE BUSHES... AND THEY LOVE MOSQUITOES", 190); }
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
image_speed = 0;
if (_g.state != "play") exit;
timer--;
// A mosquito close by: snapped up (a frog's favourite food), whatever it was doing.
if (state != "leap" && state != "snap")
{
    var _m = instance_nearest(x, y - 10, obj_mosquito);
    if (_m != noone && point_distance(x, y - 10, _m.x, _m.y) < 130)
    {
        state = "snap";
        timer = 24;
        snack = _m;
        facing = sign(_m.x - x + 0.1);
        _g.play_sfx(_g.sfx.tongue);
    }
}
var _p = instance_nearest(x, y, obj_player);
if (_p != noone && _p.hidden) _p = noone;
switch (state)
{
    case "hide":
        image_index = 3;
        if (timer <= 0 && _p != noone && abs(_p.x - x) < 150 && _p.y > y - 120 && _p.y < y + 40)
        {
            // Out it leaps, at the snake.
            state = "leap";
            facing = sign(_p.x - x + 0.1);
            // (It won't leap off into a pit or the mud: it lands short, on the ground.)
            var _tx = _p.x;
            while (abs(_tx - x) > 8 && !(is_blocking(tile_at(_tx, y + hh + 4)) && !mud_at(_tx, y + hh - 4))) _tx -= facing * 8;
            vx = clamp((_tx - x) / 36, -4.2, 4.2);
            vy = -7.5;
            _g.play_sfx(_g.sfx.croak);
            _g.burst(x, y, make_colour_rgb(90, 200, 120), 8);
        }
        break;
    case "leap":
        image_index = 1;
        if (on_ground && vy >= 0) { state = "sit"; timer = 70; vx = 0; }
        break;
    case "sit":
        image_index = 0;
        vx = 0;
        if (_p != noone) facing = sign(_p.x - x + 0.1);
        if (timer <= 0) { state = "home"; tries = 0; }
        break;
    case "home":
        // Hops back into its bush.
        image_index = on_ground ? 0 : 1;
        if (on_ground)
        {
            if (abs(home_x - x) < 8 || tries > 12) { x = home_x; vx = 0; state = "hide"; timer = 80; }
            else
            {
                tries++;
                facing = sign(home_x - x);
                vx = facing * min(2.6, abs(home_x - x) / 16);
                vy = -4.8;
            }
        }
        break;
    case "snap":
        image_index = 2;
        if (timer == 12 && instance_exists(snack)) with (snack) eaten();
        if (timer <= 0) { state = (x == home_x) ? "hide" : "sit"; timer = 30; }
        break;
}
// Fallen out of the swamp: gone.
if (y > _g.lvl_h * TILE + 40) { if (_g.net_mode == "host") _g.net_event({ t: "kill", i: net_id }); instance_destroy(); exit; }
if (state != "hide" && state != "snap")
{
    vy = min(vy + 0.4, 9);
    entity_move();
    if (on_ground && state == "home") vx = 0;
}
