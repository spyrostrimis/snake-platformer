/// The front of the sleigh, over the snakes in it. Then the snow, near and far, falling in front of everything (only what the view shows).
with (obj_xmas_sled) draw_front();
var _cam = view_camera[view_current];
var _cx = camera_get_view_x(_cam), _cy = camera_get_view_y(_cam);
var _cw = camera_get_view_width(_cam), _ch = camera_get_view_height(_cam);
var _t = obj_game.frame;
var _w = _cw + 40, _h = _ch + 40;
for (var _i = 0; _i < 90; _i++)
{
    var _z = 0.35 + (_i mod 10) * 0.075;        // how near it is
    var _x = _i * 137.51 + sin(_t * 0.015 + _i) * 22 - _t * 0.5 * _z - _cx * _z;
    var _y = _i * 71.3 + _t * (0.7 + 1.1 * _z) - _cy * _z;
    _x = _cx - 20 + ((_x mod _w) + _w) mod _w;
    _y = _cy - 20 + ((_y mod _h) + _h) mod _h;
    draw_sprite_ext(spr_xmas_flake, 0, _x, _y, _z * 0.75, _z * 0.75, _t * 0.8 + _i * 40, c_white, 0.35 + _z * 0.5);
}
