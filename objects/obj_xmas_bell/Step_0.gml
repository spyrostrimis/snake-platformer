var _g = obj_game;
swing *= 0.95;
if (wait > 0) wait--;
if (_g.state != "play" || wait > 0) exit;
var _by = noone;
with (obj_player)
{
    var _hit = abs(x - other.x) < hw + 14 && abs(y - (other.y + 18)) < hh + 18;
    if (!_hit && (tongue_t > 0 || tongue_len > 0)) _hit = point_segment_distance(other.x, other.y + 18, mouth_x(), mouth_y(), mouth_x() + facing * tongue_len, mouth_y()) < 16;
    if (_hit) _by = id;
}
if (_by == noone) exit;
wait = 34;
swing = 32;
var _s = _g.xmas.sfx, _n = 0;
with (obj_xmas_ctrl) { _n = bells; bells++; }
_g.play_sfx(_s.notes[_s.tune[_n mod array_length(_s.tune)]]);
_g.burst(x, y + 24, make_colour_rgb(255, 220, 90), 5);
if (!rung) { rung = true; _g.add_score(100, x, y - 14, _by.stats); }
if (_n == array_length(_s.tune) - 1)
{
    _g.add_score(2500, x, y - 30, _by.stats);
    xmas_say("JINGLE ALL THE WAY! 2500 POINTS!", 150);
    xmas_firework(x, y - 60);
}
