var _g = obj_game;
if (_g.state != "play" && _g.state != "title" && _g.state != "credits") exit;

// Santa flies past now and then, over the head of one of the snakes (or the title's view).
// (Online, the host says when.)
if (!net_mirror() && --santa_t <= 0)
{
    santa_t = 1500 + irandom(700);
    var _x = _g.cam_x, _y = _g.cam_y + 40;
    if (_g.state == "play")
    {
        var _k = irandom(array_length(_g.pl) - 1);
        var _v = views[_k], _far = _g.pl[_k].inst;
        _x = _v.left;
        _y = _v.top + 95;
        // (The friend's view is on the other PC: about where it is.)
        if (_g.net_mode != "" && _k != _g.my_pid && instance_exists(_far)) { _x = _far.x - 320; _y = max(95, _far.y - 170); }
    }
    xmas_make(_x - 260, _y, obj_xmas_santa, {}, 60);
    xmas_net_tell({ t: "xsanta", x: _x - 260, y: _y });
}
if (_g.state != "play") exit;

// Two bosses in one level: the game follows (its health bar, its sleep) the one that's awake.
with (obj_xmas_dreadnose) _g.boss = id;
with (obj_xmas_boss) if (active || !instance_exists(obj_xmas_dreadnose)) _g.boss = id;

// The Great Bell rings, the shield breaks, the reindeer wakes up.
if (scene_t > 0)
{
    scene_t--;
    var _s = scene_len - scene_t;
    if (_s == 150 || _s == 195 || _s == 240)
    {
        with (obj_xmas_greatbell) ring();
        if (_s == 150) { xmas_clear(); xmas_say("THE GREAT BELL RINGS!", 80); }
        with (obj_xmas_dreadnose) if (asleep) shield = (_s == 150) ? 0.7 : 0.4;
    }
    if (_s == 270)
    {
        with (obj_xmas_dreadnose) { wake(); quote = "WHO... WOKE... ME?!"; quote_t = 120; }
        xmas_clear();
        xmas_say("DREADNOSE IS AWAKE! HE HAS THE LAST LETTER!", 150);
    }
}

// Gems dropped by Santa and by beaten creatures float to a good place: never in a wall or over
// a chasm.
with (obj_gem) if (!variable_instance_exists(id, "xmas_placed")) other.gem_settle(id);
for (var _i = array_length(drops) - 1; _i >= 0; _i--)
{
    var _d = drops[_i];
    if (!instance_exists(_d.gem)) { array_delete(drops, _i, 1); continue; }
    if (_d.gem.grabbed) continue;       // (if the tongue lets go of it, it floats on)
    var _far = false;
    with (_d.gem)
    {
        x = approach(x, _d.tx, 2.5);
        xstart = x;
        base_y = approach(base_y, _d.ty, 1.8);
        _far = (x != _d.tx || base_y != _d.ty);
    }
    if (!_far) array_delete(drops, _i, 1);
}

// The finish: fireworks over the present and in both snakes' views.
if (finale_t > 0)
{
    finale_t--;
    if (finale_t mod 14 == 0 && finale_t > 60)
    {
        xmas_firework(finale_x + random_range(-260, 160), finale_y - random_range(70, 230));
        for (var _k = 0; _k < array_length(_g.pl); _k++)
        {
            var _p = _g.pl[_k];
            if (_g.net_mode != "" && _k != _g.my_pid) continue;
            if (point_distance(_p.cam_x + vw / 2, _p.cam_y, finale_x, finale_y) > 700)
                xmas_firework(_p.cam_x + random(vw), _p.cam_y + random_range(20, 130), true);
        }
    }
    if (finale_t mod 90 == 40) xmas_sfx("whizz");
    // (After the big letters, which would be drawn over it.)
    if (finale_t == 20)
    {
        xmas_say("FULL HEARTS FOR BOTH SNAKES!", 130);
        if (instance_exists(finale_by)) xmas_say("THE DOORWAY GOES BACK DOWN TO THE LEVEL", 170, finale_by.stats);
    }
}
