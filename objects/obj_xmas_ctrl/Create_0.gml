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
