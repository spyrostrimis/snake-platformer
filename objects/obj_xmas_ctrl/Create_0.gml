/// Runs Winter Wonderland: falling snow, Santa's sleigh, slippery ice, falling gems and the
/// secret's big finish. xmas_level_made makes one with the level.
santa_t = 260;          // steps until Santa flies past
drops = [];             // gems on their way down: { gem, tx, ty (where it will rest) }
with (obj_gem) xmas_placed = true;      // (the level's own gems; any other was dropped during play)

/// Where a gem let go at (_x, _y) comes to rest: just above something to stand on. undefined if
/// it would start or end in a wall, on spikes, or fall into a chasm.
gem_rest = function(_x, _y)
{
    var _tx = floor(_x / TILE), _ty = floor(_y / TILE);
    if (_tx < 1 || _tx >= obj_game.lvl_w - 1) return undefined;
    for (; _ty < obj_game.lvl_h; _ty++)
    {
        // (Walls beside it are too near for a gem at the very edge of its tile.)
        if (col_blocked(_x - 13, _ty * TILE + 16, _ty * TILE + 16) || col_blocked(_x + 13, _ty * TILE + 16, _ty * TILE + 16)) return undefined;
        var _under = grid_type(_tx, _ty + 1);
        if (grid_type(_tx, _ty) != T_EMPTY) return undefined;
        if (_under == T_SPIKES) return undefined;
        if (_under == T_EMPTY) continue;
        var _rest = (_ty + 1) * TILE - 18;
        // On the first hill the snow lies a little above its tiles.
        with (obj_xmas_slide) if (_x > x && _x < x2) _rest = min(_rest, surface(_x) - 18);
        return _rest;
    }
    return undefined;
};

/// A gem dropped during play floats to the nearest good place (or goes, if there's none near).
gem_settle = function(_gem)
{
    _gem.xmas_placed = true;
    for (var _d = 0; _d <= 9 * TILE; _d += 8) for (var _s = -1; _s <= 1; _s += 2)
    {
        var _x = _gem.x + _d * _s;
        // (Up to two tiles higher too: the edge of a chasm may be above it.)
        for (var _up = 0; _up <= 64; _up += 32)
        {
            var _y = gem_rest(_x, _gem.base_y - _up);
            if (is_undefined(_y)) continue;
            array_push(drops, { gem: _gem, tx: _x, ty: _y });
            return;
        }
    }
    instance_destroy(_gem);
};
bells = 0;              // bells rung so far (they play Jingle Bells, whichever is hit)
finale_t = 0;           // steps left of MY PRESENT IS YOU
finale_x = 0;
finale_y = 0;
finale_by = noone;      // the snake that opened the present
finale_len = 660;
scene_t = 0;            // steps left of the scene in which the Great Bell rings (the snakes wait)
scene_len = 400;
// Per snake's view: m (which kind of view, see view_for), x, y (its middle) and z (how far out);
// fx, fy, fz: the view it comes from, while t goes from 0 to 1; left, top: where it shows now.
views = [];
repeat (2) array_push(views, { m: "", x: 0, y: 0, z: 1, fx: 0, fy: 0, fz: 1, t: 1, cam: 0, left: 0, top: 0 });
vw = SPLIT_VIEW_W;       // a view's size at zoom 1: half the window, or online all of it
vh = SPLIT_VIEW_H;
lair = undefined;       // the reindeer's arena: { x1, x2, foot }
with (obj_xmas_dreadnose) other.lair = { x1: arena_x1, x2: arena_x2 + 50, foot: foot_y };

/// The tree has all its ornaments: the views go over to the Great Bell. It rings, the shield
/// breaks, and the reindeer wakes up.
bell_scene = function()
{
    if (scene_t > 0) return;
    scene_t = scene_len;
    with (obj_xmas_shot) instance_destroy();
    with (obj_xmas_cannon) if (instance_exists(gunner)) leave(gunner);
    xmas_sfx("magic");
    xmas_clear();
    xmas_say("THE CHRISTMAS TREE IS READY!", 100);
};

/// Where the view of snake _who (its stats: _p) should be: its middle and how far out it zooms.
/// Wide for the sleigh ride, the wyverns' sky and the reindeer's lair, so both snakes see all of
/// it; anywhere else it follows the snake.
view_for = function(_who, _p)
{
    if (!obj_game.split_on) return online_view_for(_who, _p);
    if (!is_undefined(lair))
    {
        var _z = 1.8;
        var _lair = { m: "lair", x: (lair.x1 + lair.x2) / 2, y: lair.foot + 44 - SPLIT_VIEW_H * _z / 2, z: _z };
        if (scene_t > 0 && scene_t < scene_len - 100) return _lair;
        if (_who.x > lair.x1 - 130) return _lair;
    }
    with (obj_xmas_sled) if (state != "done" && xmas_seat_of(_who) == id && go_t > 0) return { m: "sled", x: x + 40 + vx * 16, y: y - 30 + max(0, vy) * 10, z: 1.35 };
    with (obj_xmas_skyzone) if (_who.x > x && _who.x < x2) return { m: "sky", x: (x + x2) / 2, y: floor_y + 44 - SPLIT_VIEW_H * 2 / 2, z: 2 };
    return follow_view(_who, _p);
};

/// The same online, where one snake has the whole window: higher, but not as wide. So in the
/// wyverns' sky and the reindeer's lair it also moves along with the snake.
online_view_for = function(_who, _p)
{
    if (!is_undefined(lair))
    {
        var _z = 1.8, _half = vw * _z / 2;
        // (The lower part of the HUD is over the ground.)
        var _lair = { m: "lair", x: (lair.x1 + lair.x2) / 2, y: lair.foot + 86 - vh * _z / 2, z: _z };
        if (scene_t > 0 && scene_t < scene_len - 100) return _lair;
        if (_who.x > lair.x1 - 130) { _lair.x = clamp(_who.x, lair.x1 - 170 + _half, max(lair.x1 - 170 + _half, lair.x2 + 60 - _half)); return _lair; }
    }
    with (obj_xmas_sled) if (state != "done" && xmas_seat_of(_who) == id && go_t > 0) return { m: "sled", x: x + 60 + vx * 16, y: y - 40 + max(0, vy) * 10, z: 1.25 };
    with (obj_xmas_skyzone) if (_who.x > x && _who.x < x2)
    {
        var _half = other.vw;       // (zoom 2)
        return { m: "sky", x: clamp(_who.x, x + _half, max(x + _half, x2 - _half)), y: floor_y + 96 - other.vh, z: 2 };
    }
    // Up in the clouds, while Sir Meltsalot is awake.
    with (obj_xmas_boss) if (active && snake_in_arena(_who))
    {
        var _z = 1.35, _half = other.vw * _z / 2;
        return { m: "clouds", x: clamp(_who.x, arena_x1 - 90 + _half, max(arena_x1 - 90 + _half, arena_x2 + 90 - _half)), y: 12 * TILE - other.vh * _z / 2 + 40, z: _z };
    }
    return follow_view(_who, _p);
};

/// The view that follows a snake: far enough out to show the ground under it, with its spikes and
/// chasms, and the platforms over it. Higher up it zooms out a little more, to keep both in sight.
follow_view = function(_who, _p)
{
    // The bottom of the view: a little under the ground of this part of the level.
    var _bottom = 25 * TILE + 62;
    if (_who.y > 26 * TILE) _bottom = obj_game.lvl_h * TILE;                                    // the secret passage
    else if (_who.y < 12 * TILE && _who.x > 320 * TILE) _bottom = 9 * TILE + 100;               // the clouds
    with (obj_xmas_slide) if (_who.x < x2) _bottom = surface(_who.x + 240) + 62;                // the first hill
    // (Online the view is higher already: it hardly has to zoom out.)
    var _z1 = obj_game.split_on ? 1.1 : 1, _z2 = obj_game.split_on ? 1.45 : 1.15;
    var _top = min(_bottom - vh * _z1, _who.y - 75);
    var _z = clamp((_bottom - _top) / vh, _z1, _z2);
    // (A snake even higher than that: the view goes up with it.)
    return { m: "follow", x: _p.cam_x + vw / 2, y: _top + vh * _z / 2, z: _z };
};

/// Moves both snakes' views (online: this PC's snake's), gently from one kind of view to the next.
views_step = function()
{
    var _g = obj_game;
    var _online = (_g.net_mode != "");
    if (!_g.xmas.playing || (!_g.split_on && !_online) || array_length(_g.pl) < 2) return;
    if (_online && _g.state != "play" && _g.state != "paused" && _g.state != "clear") { camera_set_view_size(view_camera[0], 640, 360); return; }
    vw = _g.split_on ? SPLIT_VIEW_W : 640;
    vh = _g.split_on ? SPLIT_VIEW_H : 360;
    for (var _k = 0; _k < 2; _k++)
    {
        if (_online && _k != _g.my_pid) continue;
        var _view = _online ? 0 : _k;
        var _p = _g.pl[_k], _v = views[_k];
        var _who = _p.inst;
        if (!instance_exists(_who)) { var _m = _g.any_player_in(); _who = is_undefined(_m) ? noone : _m.inst; }
        if (instance_exists(_who) && (_g.state == "play" || _v.m == ""))
        {
            var _want = view_for(_who, _p);
            // (The game's own camera jumps when the snake is suddenly somewhere else: so does this.)
            var _jump = (_v.m == "" || abs(_p.cam_x - _v.cam) > 300);
            _v.cam = _p.cam_x;
            if (_jump || _want.m != _v.m)
            {
                var _e0 = _v.t * _v.t * (3 - 2 * _v.t);
                _v.fx = lerp(_v.fx, _v.x, _e0);
                _v.fy = lerp(_v.fy, _v.y, _e0);
                _v.fz = lerp(_v.fz, _v.z, _e0);
                _v.t = _jump ? 1 : 0;
                _v.m = _want.m;
                _v.x = _want.x;
                _v.y = _want.y;
                _v.z = _want.z;
            }
            else
            {
                var _follow = (_v.m == "follow");
                var _q = _follow ? 0.08 : 0.14;
                _v.x = _follow ? _want.x : lerp(_v.x, _want.x, _q);
                _v.y = lerp(_v.y, _want.y, _q);
                _v.z = lerp(_v.z, _want.z, _q);
                // However fast it flies up or falls, the snake stays in sight.
                var _half = vh * _v.z / 2;
                if (_follow) _v.y = clamp(_v.y, _who.y + 70 - _half, _who.y - 70 + _half);
            }
            _v.t = approach(_v.t, 1, 0.025);
        }
        if (_v.m == "") continue;
        var _e = _v.t * _v.t * (3 - 2 * _v.t);
        var _z = lerp(_v.fz, _v.z, _e);
        var _w = vw * _z, _h = vh * _z;
        _v.left = clamp(lerp(_v.fx, _v.x, _e) - _w / 2, 0, _g.lvl_w * TILE - _w);
        _v.top = clamp(lerp(_v.fy, _v.y, _e) - _h / 2, 0, _g.lvl_h * TILE - _h);
        var _x = _v.left, _y = _v.top;
        if (_g.shake_t > 0 && _g.state == "play") { _x += irandom_range(-5, 5); _y += irandom_range(-4, 4); }
        camera_set_view_size(view_camera[_view], _w, _h);
        camera_set_view_pos(view_camera[_view], round(_x), round(_y));
    }
};

/// The present was opened by snake _by: its message, fireworks, and full hearts for both.
finale = function(_x, _y, _by)
{
    var _g = obj_game;
    finale_t = finale_len;
    finale_x = _x;
    finale_y = _y;
    finale_by = _by;
    xmas_clear();
    xmas_sfx("magic");
    _g.play_sfx(_g.sfx.oneup);
    // (Online, the host gives the hearts.)
    if (xmas_net_joiner()) return;
    for (var _k = 0; _k < array_length(_g.pl); _k++)
    {
        var _p = _g.pl[_k];
        // A snake in its egg comes back for this.
        if (_p.out) _g.revive_player(_k, _x - 60, _y - 60);
        _p.hearts = 5;
        if (instance_exists(_p.inst)) _g.burst(_p.inst.x, _p.inst.y, make_colour_rgb(255, 90, 130), 24);
    }
    xmas_clear();
};

/// Dreadnose is beaten, at (_x, _foot): the spell is broken, and he's a shy little reindeer again,
/// at _spot. (Online, on both PCs: see scr_xmas_net.)
deer_freed = function(_x, _foot, _spot)
{
    for (var _i = -2; _i <= 2; _i++) xmas_firework(_x + _i * 60, _foot - 160 - abs(_i) * 20, _i != 0);
    xmas_make(_spot, _foot, obj_xmas_talker, { sprite_index: spr_xmas_littledeer, reach: 180,
        lines: ["I'M FREE! THANK YOU!", "NOBODY GAVE ME A CARROT FOR 100 YEARS...", "RING THE BELL! IT'S CHRISTMAS!"] });
};

/// Sir Meltsalot is beaten, at (_x, _y), his feet at _foot: he bursts into snow, and what's left of
/// him is a friendly little snowman. (Online, on both PCs.)
snowman_melted = function(_x, _y, _foot)
{
    var _g = obj_game;
    _g.burst(_x, _y, c_white, 60);
    _g.burst(_x, _y - 30, make_colour_rgb(170, 220, 255), 40);
    part_particles_create(_g.ps, _x, _y, _g.pt_dust, 24);
    with (obj_xmas_present) locked = false;
    xmas_make(_x, _foot, obj_xmas_talker, { sprite_index: spr_xmas_snowman, reach: 170,
        lines: ["I FEEL SO LIGHT!", "NO HARD FEELINGS? JUST SOFT SNOW!", "GO ON, OPEN IT!", "HAS ANYONE SEEN MY NOSE?"] });
};
