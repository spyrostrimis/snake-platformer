/// A flock of blue lights drifting round its home: a pool of soft light in the dark swamp
/// (obj_darkness cuts the light and adds the shine). When a snake comes into their trigger zone
/// they fly to it and string out round it, one after another; if they close the circle they
/// electrify it (a heart; a tail shield turns it away). Touch any one of them first with the
/// tongue or a boost and they all scatter, then try again after a while if the snake is near.
/// Running keeps the circle from closing, and far enough from home they give up.
///
/// To tune them, in GameMaker:
///   Trigger zone   the yellow obj_zone_trigger over them in the Room Editor (layer Markers).
///   Collision box  spr_blue_light's Collision Mask in the Sprite Editor: the box of each light.
///   The rest       the Settings below (or, for one flock, its Creation Code in the room).
///
/// A child of obj_enemy only so that online play shares it (is_harmless: the snakes' own
/// creature code leaves it alone). image_index carries what they're doing, see share_pose.
event_inherited();
image_speed = 0;

// ---------- Settings (times in frames, 60 a second; distances in pixels) ----------
setting("circle_time", 110);    // how long they take to close the circle
setting("circle_r", 46);        // the circle's radius
setting("fly_speed", 4.2);      // how fast they fly (a snake walks at 3.3)
setting("scatter_time", 150);   // how long they stay scattered before they try again
setting("leash_r", 320);        // they give up when the snake gets this far from their home

setting("trigger", [x - 144, y - 144, x + 144, y + 144]);   // (no zone in the room: this one)
light_box = mask_box(spr_blue_light);
hw = 4;
hh = 4;
home_x = x;
home_y = y;
seed = floor(x * 7 + y * 3) mod 1000;
count = 7;
fx = array_create(count, x);
fy = array_create(count, y);
fa = array_create(count, 1);
fvx = array_create(count, 0);   // (scattering)
fvy = array_create(count, 0);

mode = "drift";         // drift | hunt | zap | scatter
timer = 180;            // drift: frames before they may hunt; zap, scatter: frames left
progress = 0;           // hunt: how much of the circle is closed, 0 to 1
prey = 0;               // the pid of the snake they're after
ang0 = 0;               // where round the snake the circle starts
spin = 0;               // and how far it has turned since
turn = (seed mod 2 == 0) ? 1 : -1;
hold = 0;               // joiner: frames it trusts its own hit over the host's older news

is_harmless = function() { return true; };

/// The snake they're after (noone if it's gone).
prey_inst = function()
{
    var _r = noone;
    with (obj_player) if (pid == other.prey && !hidden) _r = id;
    return _r;
};

/// Light _i's place in the circle round snake _p: all bunched up at first, then strung out
/// round it as the circle closes, turning all the while.
slot_angle = function(_i) { return ang0 + turn * (spin + progress * 360 * _i / count); };
slot_x = function(_p, _i) { return _p.x + lengthdir_x(circle_r, slot_angle(_i)); };
slot_y = function(_p, _i) { return _p.y + lengthdir_y(circle_r, slot_angle(_i)); };

/// Changes what they're doing, with the start of it: the same on both PCs online.
set_mode = function(_mode)
{
    if (mode == _mode) return;
    mode = _mode;
    var _g = obj_game;
    var _p = prey_inst();
    switch (_mode)
    {
        case "hunt":
            spin = 0;
            if (_p != noone) ang0 = point_direction(_p.x, _p.y, x, y);
            _g.play_sfx(_g.sfx.buzz);
            break;
        case "zap":
            timer = 18;
            _g.play_sfx(_g.sfx.snap);
            _g.play_sfx(_g.sfx.charge);
            if (_p == noone) break;
            _g.burst(_p.x, _p.y, make_colour_rgb(140, 210, 255), 16);
            // Each PC hurts its own snake. (It comes from in front: the tail shield can block it.)
            if (!_p.remote) with (_p) take_hit(-facing, [x + facing * 30, y - 4]);
            break;
        case "scatter":
            timer = scatter_time;
            for (var _i = 0; _i < count; _i++)
            {
                var _a = point_direction(x, y, fx[_i], fy[_i]) + random_range(-40, 40);
                var _v = random_range(4, 8);
                fvx[_i] = lengthdir_x(_v, _a);
                fvy[_i] = lengthdir_y(_v, _a);
            }
            break;
    }
};

/// Hit by a snake: they scatter (nothing ever knocks them out). Online, the joiner tells the host.
kill = function(_dmg = 1, _by = noone)
{
    if (mode == "scatter" || mode == "zap") return;
    var _g = obj_game;
    _g.play_sfx(_g.sfx.pop);
    _g.burst(x, y, make_colour_rgb(120, 200, 255), 14);
    set_mode("scatter");
    if (_g.net_mode == "client") { hold = 30; _g.net_event({ t: "hit", i: net_id, d: _dmg }); }
};

/// True if snake _p touches one of the lights with its tongue or a boost.
struck_by = function(_p)
{
    var _lash = _p.tongue_t > 0 && _p.tongue_t <= 11;
    var _rush = _p.boost_t > 0 || _p.snug == "fired" || _p.sling == "flying";
    if (!_lash && !_rush) return false;
    var _mx = _p.mouth_x();
    var _my = _p.mouth_y();
    var _tip = _mx + _p.facing * _p.tongue_len;
    for (var _i = 0; _i < count; _i++)
    {
        var _x = fx[_i] + light_box.dx, _y = fy[_i] + light_box.dy;
        // (The tongue is a level line, 4 px thick either way.)
        if (_lash && abs(_y - _my) < light_box.hh + 4 && _x > min(_mx, _tip) - light_box.hw - 4 && _x < max(_mx, _tip) + light_box.hw + 4) return true;
        if (_rush && abs(_x - _p.x) < _p.hw + light_box.hw && abs(_y - _p.y) < _p.hh + light_box.hh) return true;
    }
    return false;
};

/// What they're doing, as one number for image_index (0 drifting, 1-99 hunting: the circle so
/// far, 110 scattered, 120 the zap; + 128 if they're after player 2), and back.
share_pose = function()
{
    var _n = 0;
    if (mode == "hunt") _n = 1 + round(progress * 98);
    else if (mode == "scatter") _n = 110;
    else if (mode == "zap") _n = 120;
    image_index = _n + 128 * prey;
};
read_pose = function()
{
    var _n = floor(image_index);
    prey = _n div 128;
    _n = _n mod 128;
    progress = (_n >= 1 && _n < 100) ? (_n - 1) / 98 : 0;
    set_mode((_n == 0) ? "drift" : ((_n < 100) ? "hunt" : ((_n == 110) ? "scatter" : "zap")));
};

/// How charged they look: 0 calm blue, 1 white-hot.
heat = function() { return (mode == "zap") ? 1 : ((mode == "hunt") ? progress : 0); };

/// Lights up the dark around the flock (drawn into the darkness surface, offset by the view).
light_cut = function(_cx, _cy)
{
    draw_sprite_ext(spr_light, 0, x - _cx, y - _cy, 1.5, 1.5, 0, c_white, 0.75);
    for (var _i = 0; _i < count; _i++) draw_sprite_ext(spr_light, 0, fx[_i] - _cx, fy[_i] - _cy, 0.35, 0.35, 0, c_white, fa[_i]);
};

/// The blue shine (drawn additively, in the world, over the darkness), and their sparks: along
/// the closed part of the circle while they hunt, and into the snake when they zap it.
shine = function()
{
    var _blue = merge_colour(make_colour_rgb(60, 150, 255), make_colour_rgb(200, 230, 255), heat());
    draw_sprite_ext(spr_light, 0, x, y, 1.3, 1.3, 0, make_colour_rgb(20, 60, 120), 0.45);
    var _size = 0.22 + 0.14 * heat();
    for (var _i = 0; _i < count; _i++) draw_sprite_ext(spr_light, 0, fx[_i], fy[_i], _size, _size, 0, _blue, fa[_i]);
    if (mode == "hunt" && progress > 0.35) for (var _i = 1; _i < count; _i++) bolt(fx[_i - 1], fy[_i - 1], fx[_i], fy[_i], progress * 0.7);
    if (mode == "zap")
    {
        var _p = prey_inst();
        for (var _i = 0; _i < count; _i++)
        {
            bolt(fx[_i], fy[_i], fx[(_i + 1) mod count], fy[(_i + 1) mod count], 1);
            if (_p != noone) bolt(fx[_i], fy[_i], _p.x, _p.y, 1);
        }
    }
};

/// A jagged spark from one point to another.
bolt = function(_x1, _y1, _x2, _y2, _alpha)
{
    draw_set_colour(make_colour_rgb(170, 220, 255));
    draw_set_alpha(_alpha);
    var _px = _x1, _py = _y1;
    for (var _k = 1; _k <= 4; _k++)
    {
        var _j = (_k < 4) ? 5 : 0;
        var _nx = lerp(_x1, _x2, _k / 4) + random_range(-_j, _j);
        var _ny = lerp(_y1, _y2, _k / 4) + random_range(-_j, _j);
        draw_line_width(_px, _py, _nx, _ny, 2);
        _px = _nx;
        _py = _ny;
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
};
