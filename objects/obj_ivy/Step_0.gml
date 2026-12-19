var _g = obj_game;
if (_g.state != "play") exit;
t++;
timer--;
var _p = noone;
with (obj_player) if (!hidden && abs(x - other.x) < 86 && y > other.y + 20 && y < other.y + 150) _p = id;
switch (state)
{
    case "sway":
        image_index = (t div 30) mod 2;
        if (_p != noone)
        {
            state = "coil";
            timer = 20;
            facing = sign(_p.x - x + 0.1);
            _g.play_sfx(_g.sfx.rattle);
            if (!variable_global_exists("ivy_told")) { global.ivy_told = true; _g.say_here("WATCH OUT FOR THE SLAPPING IVY!", 150); }
        }
        break;
    case "coil":
        image_index = 2;
        if (timer <= 0) { state = "lash"; timer = 14; lash_t = 0; _g.play_sfx(_g.sfx.whip); }
        break;
    case "lash":
        image_index = 3;
        lash_t++;
        if (lash_t <= 6)
        {
            var _me = id;
            with (obj_player) if (!remote && !hidden && invuln == 0 && (x - _me.x) * _me.facing > -14 && abs(x - _me.x) < 84 && y > _me.y + 36 && y < _me.y + 140)
            {
                take_hit(_me.facing);
                vx = _me.facing * 6;
                vy = -5;
                _g.play_sfx(_g.sfx.smash);
                _g.burst(x, y, c_white, 8);
            }
        }
        if (timer <= 0) { state = "rest"; timer = 50; }
        break;
    case "rest":
        image_index = (t div 30) mod 2;
        if (timer <= 0) state = "sway";
        break;
    case "swiped":
        // Swung up out of the way by a tongue: harmless. Then it settles, and waits a little.
        image_index = 0;
        if (timer <= 0) { state = "rest"; timer = 30; }
        break;
}
