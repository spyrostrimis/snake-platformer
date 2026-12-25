/// Runs Winter Wonderland: falling snow, Santa's sleigh, slippery ice, falling gems and the
/// secret's big finish. xmas_level_made makes one with the level.
santa_t = 260;          // steps until Santa flies past
drops = [];             // gems on their way down from the sleigh
bells = 0;              // bells rung so far (they play Jingle Bells, whichever is hit)
finale_t = 0;           // steps left of MY PRESENT IS YOU
finale_x = 0;
finale_y = 0;
finale_by = noone;      // the snake that opened the present
finale_len = 660;
scene_t = 0;            // steps left of the scene in which the Great Bell rings (the snakes wait)
scene_len = 400;
views = [];             // per snake's view: { k (0: the game's own view, 1: this one), x, y (its middle), z (how far out) }
repeat (2) array_push(views, { k: 0, x: 0, y: 0, z: 1 });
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
    obj_game.clear_messages();
    obj_game.say("THE CHRISTMAS TREE IS READY!", 100);
};

/// Where the view of snake _who should be: its middle and how far out it zooms, or undefined for
/// the game's own view. Wide for the sleigh ride, the wyverns' sky and the reindeer's lair, so
/// both snakes see all of it.
view_for = function(_who)
{
    if (!is_undefined(lair))
    {
        var _z = 1.8;
        var _lair = { x: (lair.x1 + lair.x2) / 2, y: lair.foot + 44 - SPLIT_VIEW_H * _z / 2, z: _z };
        if (scene_t > 0 && scene_t < scene_len - 100) return _lair;
        if (_who.x > lair.x1 - 130) return _lair;
    }
    with (obj_xmas_sled) if (state != "done" && xmas_seat_of(_who) == id && go_t > 0) return { x: x + 40 + vx * 16, y: y - 30 + max(0, vy) * 10, z: 1.35 };
    with (obj_xmas_skyzone) if (_who.x > x && _who.x < x2) return { x: (x + x2) / 2, y: floor_y + 44 - SPLIT_VIEW_H * 2 / 2, z: 2 };
    return undefined;
};

/// Moves the views gently between the game's own and view_for's.
views_step = function()
{
    var _g = obj_game;
    if (!_g.split_on || !_g.xmas.playing) return;
    for (var _k = 0; _k < 2; _k++)
    {
        var _p = _g.pl[_k], _v = views[_k];
        var _who = _p.inst;
        if (!instance_exists(_who)) { var _m = _g.any_player_in(); _who = is_undefined(_m) ? noone : _m.inst; }
        var _want = instance_exists(_who) ? view_for(_who) : undefined;
        if (_g.state == "play")
        {
            if (!is_undefined(_want))
            {
                var _q = (_v.k == 0) ? 1 : 0.14;
                _v.x = lerp(_v.x, _want.x, _q);
                _v.y = lerp(_v.y, _want.y, _q);
                _v.z = lerp(_v.z, _want.z, _q);
            }
            _v.k = approach(_v.k, is_undefined(_want) ? 0 : 1, 0.025);
        }
        if (_v.k <= 0) continue;
        var _e = _v.k * _v.k * (3 - 2 * _v.k);
        var _z = lerp(1, _v.z, _e);
        var _w = SPLIT_VIEW_W * _z, _h = SPLIT_VIEW_H * _z;
        var _x = clamp(lerp(_p.cam_x + SPLIT_VIEW_W / 2, _v.x, _e) - _w / 2, 0, _g.lvl_w * TILE - _w);
        var _y = clamp(lerp(_p.cam_y + SPLIT_VIEW_H / 2, _v.y, _e) - _h / 2, 0, _g.lvl_h * TILE - _h);
        if (_g.shake_t > 0 && _g.state == "play") { _x += irandom_range(-5, 5); _y += irandom_range(-4, 4); }
        camera_set_view_size(view_camera[_k], _w, _h);
        camera_set_view_pos(view_camera[_k], round(_x), round(_y));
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
    _g.clear_messages();
    xmas_sfx("magic");
    _g.play_sfx(_g.sfx.oneup);
    for (var _k = 0; _k < array_length(_g.pl); _k++)
    {
        var _p = _g.pl[_k];
        // A snake in its egg comes back for this.
        if (_p.out) _g.revive_player(_k, _x - 60, _y - 60);
        _p.hearts = 5;
        if (instance_exists(_p.inst)) _g.burst(_p.inst.x, _p.inst.y, make_colour_rgb(255, 90, 130), 24);
    }
    _g.clear_messages();
};
