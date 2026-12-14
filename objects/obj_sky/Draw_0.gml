/// The sky: a vertical gradient filling the camera view being drawn, behind every layer.
var _l = obj_game.lvl;
var _cam = view_camera[view_current];
var _cx = camera_get_view_x(_cam);
var _cy = camera_get_view_y(_cam);
var _cw = camera_get_view_width(_cam);
var _ch = camera_get_view_height(_cam);
var _top = _l.sky_top, _bot = _l.sky_bottom;
// (The swamps: from blue-green to purple along the level.)
if (!is_undefined(_l.shift)) { _top = merge_colour(_top, _l.shift.top, obj_game.shift_t); _bot = merge_colour(_bot, _l.shift.bottom, obj_game.shift_t); }
draw_rectangle_colour(_cx, _cy, _cx + _cw, _cy + _ch, _top, _top, _bot, _bot, false);
