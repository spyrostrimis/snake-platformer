var _g = obj_game;
if (_g.state != "play" && _g.state != "title" && _g.state != "credits") exit;

// Santa flies past now and then, over the head of one of the snakes (or the title's view).
if (--santa_t <= 0)
{
    santa_t = 1500 + irandom(700);
    var _x = _g.cam_x, _y = _g.cam_y + 40;
    if (_g.state == "play")
    {
        var _p = _g.pl[irandom(array_length(_g.pl) - 1)];
        _x = _p.cam_x;
        _y = _p.cam_y + 34;
    }
    xmas_make(_x - 260, _y, obj_xmas_santa, {}, 60);
}
if (_g.state != "play") exit;

// His gems float down until they are just above something to stand on.
for (var _i = array_length(drops) - 1; _i >= 0; _i--)
{
    var _d = drops[_i];
    if (!instance_exists(_d) || _d.grabbed) { array_delete(drops, _i, 1); continue; }
    _d.base_y += 1.8;
    var _t = tile_at(_d.x, _d.base_y + 18);
    if (is_blocking(_t) || _t == T_ONEWAY || _d.base_y > _g.lvl_h * TILE) array_delete(drops, _i, 1);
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
            if (point_distance(_p.cam_x + SPLIT_VIEW_W / 2, _p.cam_y, finale_x, finale_y) > 700)
                xmas_firework(_p.cam_x + random(SPLIT_VIEW_W), _p.cam_y + random_range(20, 130), true);
        }
    }
    if (finale_t mod 90 == 40) xmas_sfx("whizz");
    // (After the big letters, which would be drawn over it.)
    if (finale_t == 20)
    {
        _g.say("FULL HEARTS FOR BOTH SNAKES!", 130);
        if (instance_exists(finale_by)) _g.say("THE DOORWAY GOES BACK DOWN TO THE LEVEL", 170, finale_by.stats);
    }
}
