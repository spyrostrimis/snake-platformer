/// The big Christmas tree in the wyverns' sky (obj_xmas_skyzone). The wyverns stole its ornaments:
/// it needs TREE_NEEDS of them back, each knocked down by a snowball cannon right over the tree.
/// Wherever one lands on it, it rolls along the branches to a place of its own, so they're
/// spread evenly, and a golden garland comes with it.
/// With all of them on, it lights up, the Great Bell rings and the reindeer's shield falls.
image_speed = 0;
lit = 0;
got = [];               // the ornaments on it: { dx, dy (where it is now, from the tree's foot), x0, y0
                        // (where it landed), place (its place's number), col, t (steps since) }
// Their places: across (1: half the picture's width) and up (1: its height).
places = [[0.02, 0.77], [-0.3, 0.57], [0.31, 0.55], [-0.5, 0.31], [0.5, 0.295]];
spawn_t = 30;           // steps until the next wyvern comes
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
    // The nearest free place.
    var _best = -1, _near = infinity;
    for (var _i = 0; _i < TREE_NEEDS; _i++)
    {
        var _free = true;
        for (var _k = 0; _k < array_length(got); _k++) if (got[_k].place == _i) _free = false;
        var _d = point_distance(_px, _py, x + places[_i][0] * tw / 2, y - places[_i][1] * th);
        if (_free && _d < _near) { _near = _d; _best = _i; }
    }
    xmas_net_tell({ t: "xhang", x: _px, y: _py, c: _col, p: _best });
    hang_at(_px, _py, _col, _best, _by);
};

/// The same, its place chosen. (Online, on both PCs: _by is undefined on the joiner's.)
hang_at = function(_px, _py, _col, _best, _by)
{
    if (done) return;
    var _g = obj_game;
    array_push(got, { dx: _px - x, dy: _py - y, x0: _px - x, y0: _py - y, place: _best, col: _col, t: 0 });
    var _n = array_length(got);
    if (!xmas_net_joiner()) _g.add_score(2000, _px, _py - 20, _by);
    _g.burst(_px, _py, make_colour_hsv(irandom(255), 120, 255), 24);
    _g.play_sfx(_g.xmas.sfx.notes[[2, 3, 0, 1, 1][_n - 1]]);
    _g.play_sfx(_g.sfx.right);
    xmas_clear();
    if (_n < TREE_NEEDS) { xmas_say("ORNAMENT " + string(_n) + " OF " + string(TREE_NEEDS) + "!", 90); return; }
    done = true;
    if (!xmas_net_joiner()) with (obj_xmas_wyvern) if (!flee) fly_off(["HMPH!", "WE NEVER LIKED THAT TREE!", "IT LOOKED BETTER ON ME!"]);
    with (obj_xmas_ctrl) bell_scene();
};
