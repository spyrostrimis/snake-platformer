/// Mistletoe: when both snakes are under it together, there's a kiss, and a heart for each.
image_speed = 0;
kissed = false;
near_t = 0;

/// Both snakes are under it. (Online the host says when, and gives the hearts.)
kiss = function()
{
    if (kissed) return;
    kissed = true;
    var _g = obj_game;
    var _mx = 0, _my = 0, _n = max(1, instance_number(obj_player));
    with (obj_player) { _mx += x / _n; _my += y / _n; }
    xmas_sfx("kiss");
    _g.play_sfx(_g.sfx.right);
    _g.burst(_mx, _my - 10, make_colour_rgb(255, 90, 150), 40);
    if (xmas_net_joiner()) return;
    for (var _k = 0; _k < 2; _k++)
    {
        _g.pl[_k].hearts = min(5, _g.pl[_k].hearts + 1);
        _g.add_score(1000, _mx - 30 + _k * 60, _my - 40, _g.pl[_k]);
    }
    _g.say(choose("SMOOCH! A HEART FOR EACH!", "MWAH! A HEART FOR EACH!", "SSSSMOOCH! A HEART FOR EACH!"), 130);
    xmas_net_tell({ t: "xkiss", i: net_id });
};
