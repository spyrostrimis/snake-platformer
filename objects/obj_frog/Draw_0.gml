/// The frog (its art faces right, the bottom of the sprite on the floor); snapping, its tongue
/// shoots out to the nearest mosquito.
var _f = floor(image_index);
if (_f == 2)
{
    var _m = instance_nearest(x, y - 10, obj_mosquito);
    var _mx = x + facing * 8;
    var _my = y - 4;
    var _tx = _mx + facing * 30, _ty = _my - 10;
    if (_m != noone && point_distance(x, y, _m.x, _m.y) < 150) { _tx = _m.x; _ty = _m.y; }
    draw_line_width_colour(_mx, _my, _tx, _ty, 4, make_colour_rgb(230, 90, 130), make_colour_rgb(255, 120, 160));
    draw_circle_colour(_tx, _ty, 4, make_colour_rgb(255, 120, 160), make_colour_rgb(255, 120, 160), false);
}
draw_sprite_ext(sprite_index, _f, x, y + hh, facing, 1, 0, c_white, 1);
