var _g = obj_game;
var _play = _g.state == "play";
// Paused (or the level is over): mid-hunt they hang still. Drifting, they're only scenery.
if (!_play && mode != "drift") exit;

// The first flock a snake of this PC comes near: what they do (once a game).
if (_play && !variable_global_exists("lights_told"))
{
    var _near = false;
    with (obj_player) if (!remote && !hidden && other.near_trigger(id, 40)) _near = true;
    if (_near) { global.lights_told = true; _g.say_here("DON'T LET THE BLUE LIGHTS CIRCLE YOU! LASH THEM!", 200); }
}

// ---------- What they do ----------
if (hold > 0) hold--;
if (_play && net_mirror())
{
    // Online, the joiner's flocks do what the host's do.
    if (hold == 0) read_pose();
}
else if (_play)
{
    if (timer > 0) timer--;
    switch (mode)
    {
        case "drift":
            // (Not during a boss fight, nor after a snake that is still blinking from a hit.)
            if (timer > 0 || (instance_exists(_g.boss) && _g.boss.active)) break;
            var _best = infinity;
            var _found = noone;
            with (obj_player)
            {
                var _d = point_distance(x, y, other.home_x, other.home_y);
                if (!hidden && invuln == 0 && other.near_trigger(id) && _d < _best) { _best = _d; _found = id; }
            }
            if (_found != noone) { prey = _found.pid; progress = 0; set_mode("hunt"); }
            break;

        case "hunt":
            var _p = prey_inst();
            if (_p == noone || point_distance(_p.x, _p.y, home_x, home_y) > leash_r || (instance_exists(_g.boss) && _g.boss.active))
            {
                timer = 60;
                set_mode("drift");
                break;
            }
            // The circle only grows while they keep up with the snake.
            var _there = 0;
            for (var _i = 0; _i < count; _i++) if (point_distance(fx[_i], fy[_i], slot_x(_p, _i), slot_y(_p, _i)) < 28) _there++;
            var _step = 1 / max(1, circle_time);
            if (_there >= count - 1) progress += _step;
            else progress = max(0, progress - _step * 0.5);
            if (_p.invuln > 0) progress = min(progress, 0.9);
            if (progress >= 1) { progress = 1; set_mode("zap"); }
            break;

        case "zap":
            if (timer <= 0) set_mode("scatter");
            break;

        case "scatter":
            if (timer <= 0) set_mode("drift");
            break;
    }
}

// ---------- How they fly ----------
var _t = _g.frame * 0.02 + seed;
var _speed = fly_speed;
var _prey = prey_inst();
if (mode == "hunt" || mode == "zap") spin += 1.2;
var _sx = 0;
var _sy = 0;
for (var _i = 0; _i < count; _i++)
{
    if (mode == "scatter")
    {
        // Flung away, slowing, dim and flickering.
        fx[_i] += fvx[_i];
        fy[_i] += fvy[_i];
        fvx[_i] *= 0.94;
        fvy[_i] *= 0.94;
        fa[_i] = 0.25 + 0.2 * sin(_g.frame * 0.5 + _i * 2);
    }
    else
    {
        var _tx, _ty;
        if (mode != "drift" && _prey != noone)
        {
            _tx = slot_x(_prey, _i);
            _ty = slot_y(_prey, _i);
            fa[_i] = 1;
        }
        else
        {
            // The flock drifts lazily round its home, and each light loops about it, blinking.
            var _k = _t * (1 + _i * 0.13) + _i * 2.1;
            _tx = home_x + sin(_t * 0.7) * 26 + sin(_k * 1.3) * (22 + _i * 4) + cos(_k * 0.7) * 10;
            _ty = home_y + sin(_t * 0.9 + 1) * 14 + cos(_k * 1.7) * (12 + _i * 2) + sin(_k * 0.5) * 6;
            fa[_i] = 0.45 + 0.55 * max(0, sin(_k * 3 + _i));
        }
        var _d = point_distance(fx[_i], fy[_i], _tx, _ty);
        var _a = point_direction(fx[_i], fy[_i], _tx, _ty);
        var _v = min(_d, _speed);
        fx[_i] += lengthdir_x(_v, _a);
        fy[_i] += lengthdir_y(_v, _a);
    }
    _sx += fx[_i];
    _sy += fy[_i];
}
// The flock's middle (its pool of light).
x = _sx / count;
y = _sy / count;

// ---------- Struck by a snake of this PC ----------
if (_play && mode != "scatter" && mode != "zap")
{
    var _by = noone;
    with (obj_player) if (!remote && !hidden && other.struck_by(id)) _by = id;
    if (_by != noone) kill(1, _by);
}
if (!net_mirror()) share_pose();
