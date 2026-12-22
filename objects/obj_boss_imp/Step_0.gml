var _g = obj_game;
if (!ready)
{
    // Her floor (worked out the same on both PCs), and how high she floats over it.
    ready = true;
    var _ty = floor(y / TILE);
    while (_ty < _g.lvl_h && !is_blocking(grid_type(floor(x / TILE), _ty))) _ty++;
    ground_y = _ty * TILE;
    hover_y = ground_y - 14 - hh;    // (low enough to lash from the ground, at any size)
    y = hover_y;
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
if (_g.state != "play") exit;
t += 0.05;
if (!active) { image_index = 4; y = hover_y - 20 + sin(t) * 6; exit; }
var _angry = hp <= hp_max / 2;
timer--;
if (spit_cd > 0) spit_cd--;
var _p = instance_nearest(x, y, obj_player);
if (_p != noone && _p.hidden) _p = noone;

// Every hit: she shrieks and vanishes, to turn up behind the snake.
if (hp < last_hp)
{
    last_hp = hp;
    _g.play_sfx(_g.sfx.growl);
    state = "vanish";
    timer = 36;
}

switch (state)
{
    case "stalk":
        if (_p == noone) { image_index = (_g.frame div 12) mod 2; break; }
        // Faced: she hides her eyes and fades, drifting back a little.
        var _faced = (_p.facing == sign(x - _p.x)) || abs(x - _p.x) < 6;
        if (_faced)
        {
            image_index = 4;
            x += sign(x - _p.x) * 0.4;
            y = approach(y, hover_y - 30 + sin(t) * 8, 1);
        }
        else
        {
            // Its back is turned: creep up on it (stopping just short), and spit fire.
            image_index = (_g.frame div 10) mod 2;
            facing = (_p.x >= x) ? 1 : -1;
            var _tx = _p.x - facing * (52 + hw);
            x = approach(x, _tx, _angry ? 2.3 : 1.7);
            y = approach(y, clamp(_p.y - 40 * size, hover_y - 90, hover_y) + sin(t * 2) * 6, 1.5);
            if (spit_cd == 0 && point_distance(x, y, _p.x, _p.y) < 240)
            {
                var _a = point_direction(x + facing * 30 * size, y - 20 * size, _p.x, _p.y);
                fire(x + facing * 30 * size, y - 20 * size, lengthdir_x(4.2, _a), lengthdir_y(4.2, _a), 0);
                _g.play_sfx(_g.sfx.throw_);
                spit_cd = _angry ? 45 : 65;
            }
        }
        // Time for a spell (faced or not).
        if (timer <= 0)
        {
            state = "cast";
            timer = _angry ? 34 : 44;
            var _n = _angry ? 4 : 3;
            var _k = irandom(_n - 1);
            if (_k == kind) _k = (_k + 1) mod _n;
            kind = _k;
            facing = (_p.x >= x) ? 1 : -1;
            _g.play_sfx(_g.sfx.charge);
        }
        break;

    case "cast":
        // Arms up, a ball of fire between her hands: solid, she can be hit now.
        image_index = 2;
        y = approach(y, hover_y - 20, 1.5);
        if (_g.frame mod 3 == 0) _g.burst(x, y - spell_dy, make_colour_rgb(255, 160, 40), 2);
        if (timer <= 0)
        {
            state = "fire";
            shots = 0;
            ang = random(360);
            var _len = [46, 48, 64, 80];
            timer = _len[kind];
        }
        break;

    case "fire":
        image_index = 2;
        var _ox = x, _oy = y - spell_dy;
        switch (kind)
        {
            case 0:
                // Fans of fireballs at the snake: three (four, angry), every 15 steps.
                if (timer mod 15 == 0 && _p != noone)
                {
                    var _base = point_direction(_ox, _oy, _p.x, _p.y);
                    var _m = _angry ? 3 : 2;
                    for (var _i = -_m; _i <= _m; _i++) fire(_ox, _oy, lengthdir_x(4, _base + _i * 13), lengthdir_y(4, _base + _i * 13), 0);
                    _g.play_sfx(_g.sfx.throw_);
                }
                break;
            case 1:
                // Rings of fire, each turned a little from the last.
                if (timer mod 16 == 0)
                {
                    var _c = _angry ? 14 : 12;
                    for (var _i = 0; _i < _c; _i++) fire(_ox, _oy, lengthdir_x(3.2, ang + _i * 360 / _c), lengthdir_y(3.2, ang + _i * 360 / _c), 0);
                    ang += 360 / _c / 2;
                    _g.play_sfx(_g.sfx.smash);
                }
                break;
            case 2:
                // A spiral: two (three, angry) streams turning round her.
                if (timer mod 4 == 0)
                {
                    var _st = _angry ? 3 : 2;
                    for (var _i = 0; _i < _st; _i++) fire(_ox, _oy, lengthdir_x(3.4, ang + _i * 360 / _st), lengthdir_y(3.4, ang + _i * 360 / _st), 0);
                    ang += 14;
                    if (timer mod 12 == 0) _g.play_sfx(_g.sfx.throw_);
                }
                break;
            case 3:
                // Fire raining down over the field (gaps to stand in).
                if (timer mod 5 == 0)
                {
                    var _rx = random_range(arena_x1, arena_x2);
                    fire(_rx, ground_y - 330, random_range(-0.4, 0.4), 2.2, 0.08);
                }
                break;
        }
        if (timer <= 0) { state = "stalk"; timer = _angry ? irandom_range(90, 120) : irandom_range(130, 170); }
        break;

    case "vanish":
        // Gone in a puff... and back behind the snake.
        image_index = 4;
        if (timer == 20) _g.burst(x, y, make_colour_rgb(120, 40, 90), 16);
        if (timer <= 0)
        {
            if (_p != noone) x = clamp(_p.x - _p.facing * 180, arena_x1 + 40, arena_x2 - 40);
            y = hover_y;
            _g.burst(x, y, make_colour_rgb(255, 120, 60), 16);
            state = "stalk";
            timer = 60;
            spit_cd = 40;
        }
        break;
}
x = clamp(x, arena_x1 + 30, arena_x2 - 30);
