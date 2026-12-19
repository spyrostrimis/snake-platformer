/// Malvira (her art faces right): a faint ghost while she's shy, a glow round her spell while
/// she casts, white when hit, then fading in and out while safe.
var _f = floor(image_index);
if (_f == 2)
{
    gpu_set_blendmode(bm_add);
    draw_set_colour(make_colour_rgb(255, 120, 30));
    draw_set_alpha(0.3 + 0.15 * sin(obj_game.frame * 0.5));
    draw_circle(x, y - 66, 30, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    gpu_set_blendmode(bm_normal);
}
var _flash = flash_white();
if (_flash) gpu_set_fog(true, c_white, 0, 0);
draw_sprite_ext(sprite_index, _f, x, y, facing, 1, 0, c_white, ((_f == 4) ? 0.25 : 1) * safe_alpha());
if (_flash) gpu_set_fog(false, c_white, 0, 0);
