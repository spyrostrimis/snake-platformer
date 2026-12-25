var _g = obj_game;
if (_g.state != "play" || kissed || net_mirror() || array_length(_g.pl) < 2) exit;
var _n = 0;
with (obj_player) if (abs(x - other.x) < 46 && y > other.y && y - other.y < 170) _n++;
near_t = (_n == 2) ? near_t + 1 : 0;
if (near_t >= 24) kiss();
