/// The big Christmas tree in the wyverns' sky (obj_xmas_skyzone). The wyverns stole its ornaments:
/// it needs TREE_NEEDS of them back, each shot down by a snowball cannon right over the tree.
/// With all of them on, it lights up, the Great Bell rings and the reindeer's shield falls.
image_speed = 0;
lit = 0;
got = [];               // the ornaments on it: { dx, dy (from its foot), col }
spawn_t = 30;           // steps until the next wyvern comes
next_col = 0;
done = false;
tw = 260 * image_xscale;
th = 380 * image_yscale;

/// True if (_px, _py) is in the tree, _in pixels or more from its edge.
covers = function(_px, _py, _in = 0)
{
    var _k = (_py - (y - th * 0.9)) / (th * 0.8);
    return _k > 0 && _k < 1 && abs(_px - x) < tw * 0.47 * (0.16 + 0.84 * _k) - _in;
};

/// An ornament landed on it at (_px, _py), shot down by snake _by (its stats).
hang = function(_px, _py, _col, _by)
{
    if (done) return;
    var _g = obj_game;
    array_push(got, { dx: _px - x, dy: _py - y, col: _col });
    var _n = array_length(got);
    _g.add_score(2000, _px, _py - 20, _by);
    _g.burst(_px, _py, make_colour_hsv(irandom(255), 120, 255), 24);
    _g.play_sfx(_g.xmas.sfx.notes[[2, 3, 0, 1, 1][_n - 1]]);
    _g.play_sfx(_g.sfx.right);
    _g.clear_messages();
    if (_n < TREE_NEEDS) { _g.say("ORNAMENT " + string(_n) + " OF " + string(TREE_NEEDS) + "!", 90); return; }
    done = true;
    with (obj_xmas_wyvern) flee = true;
    with (obj_xmas_ctrl) bell_scene();
};
