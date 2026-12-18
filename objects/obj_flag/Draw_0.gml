/// Each snake has its own checkpoint, so each view shows the flag as its own snake left it:
/// green once that snake has touched it, red until then (the other snake's touch doesn't
/// count). Split screen: the top view is player 1's, the bottom one player 2's; online, this
/// PC's snake; alone, the one snake.
var _g = obj_game;
var _pid = 0;
if (_g.net_mode != "") _pid = _g.my_pid;
else if (_g.split_on) _pid = view_current;
_pid = clamp(_pid, 0, array_length(reached) - 1);
draw_sprite_ext(sprite_index, reached[_pid] ? 1 : 0, x, y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
