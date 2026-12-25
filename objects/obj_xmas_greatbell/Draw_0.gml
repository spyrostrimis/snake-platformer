var _g = obj_game;
var _t = _g.frame;
if (open)
{
    gpu_set_blendmode(bm_add);
    draw_circle_colour(x, y - 170, 150 + sin(_t * 0.1) * 12, make_colour_rgb(150, 110, 30), c_black, false);
    gpu_set_blendmode(bm_normal);
}
draw_sprite_ext(spr_xmas_greatbell, 0, x, y - 262, 1, 1, sin(_t * 0.11) * swing + (open ? sin(_t * 0.06) * 4 : 0), c_white, 1);
draw_sprite(sprite_index, 0, x, y);
// (The waves of its ringing.)
if (swing > 4)
{
    draw_set_colour(make_colour_rgb(255, 240, 170));
    for (var _i = 0; _i < 3; _i++)
    {
        var _r = (_t * 5 + _i * 60) mod 180;
        draw_set_alpha((1 - _r / 180) * min(1, swing / 14));
        draw_circle(x, y - 150, 60 + _r, true);
        draw_circle(x, y - 150, 61 + _r, true);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
}
if (open) xmas_rainbow_text(x, y - 66 + sin(_t * 0.1) * 3, "RING ME!", 0.5);
