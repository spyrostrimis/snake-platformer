/// The frog queen (art 0.8 scale, her feet at the bottom of the sprite). Licking, her tongue
/// shoots out to the nearest mosquito; white when hit, then fading in and out while safe.
var _f = floor(image_index);
if (_f == 4)
{
    var _mx = x + facing * 8;
    var _my = mouth_y();
    var _m = instance_nearest(_mx, _my, obj_mosquito);
    var _tx = _mx + facing * 40, _ty = _my + 26;      // (no mosquito: her tongue lolls out)
    if (_m != noone && point_distance(_mx, _my, _m.x, _m.y) < 300) { _tx = _m.x; _ty = _m.y; }
    var _pink = make_colour_rgb(255, 110, 160);
    draw_line_width_colour(_mx, _my, _tx, _ty, 9, make_colour_rgb(200, 60, 110), _pink);
    draw_circle_colour(_tx, _ty, 8, _pink, make_colour_rgb(255, 160, 200), false);
}
var _flash = flash_white();
if (_flash) gpu_set_fog(true, c_white, 0, 0);
draw_sprite_ext(sprite_index, _f, x, y + hh, facing * art_scale, art_scale, 0, c_white, safe_alpha());
if (_flash) gpu_set_fog(false, c_white, 0, 0);
