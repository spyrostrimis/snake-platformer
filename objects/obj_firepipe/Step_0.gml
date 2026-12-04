var _g = obj_game;
if (_g.state != "play") exit;
var _c = (_g.frame + phase) mod period;
image_index = (_c < PIPE_WARN) ? 1 : 0;
if (_c >= PIPE_WARN && _c < PIPE_WARN + PIPE_FIRE)
{
    // The jet: it hurts this PC's snakes in it.
    var _x1 = x + dir * 18;
    var _x2 = x + dir * (18 + len * TILE);
    var _l = min(_x1, _x2), _r = max(_x1, _x2);
    var _t = y - 13, _b = y + 13;
    var _d = dir;
    with (obj_player) if (!remote && !hidden && invuln == 0 && x + hw > _l && x - hw < _r && y + hh > _t && y - hh < _b) take_hit(_d);
    // The roar, if a snake is near enough to hear it.
    if (_c == PIPE_WARN)
    {
        var _near = false;
        with (obj_player) if (abs(x - other.x) < 520 && abs(y - other.y) < 300) _near = true;
        if (_near) _g.play_sfx(_g.sfx.hiss);
    }
}
