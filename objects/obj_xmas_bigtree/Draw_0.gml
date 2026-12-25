var _g = obj_game;
var _t = _g.frame;
lit = approach(lit, done ? 1 : 0, 0.02);
draw_sprite_ext(sprite_index, 2, x, y, image_xscale, image_yscale, 0, c_white, 1);
// Its star comes with the last ornament, and all its little lights.
if (lit > 0)
{
    draw_sprite_ext(sprite_index, 0, x, y, image_xscale, image_yscale, 0, c_white, lit);
    draw_sprite_ext(sprite_index, 1, x, y, image_xscale, image_yscale, 0, c_white, lit * (0.7 + 0.3 * sin(_t * 0.1)));
    if (_t mod 5 == 0) part_particles_create_colour(_g.ps, x + random_range(-tw, tw) * 0.45, y - random_range(30, th), _g.pt_spark, make_colour_hsv(irandom(255), 130, 255), 1);
    if (_g.state == "play" && view_current == 0 && _t mod 70 == 0) xmas_firework(x + random_range(-220, 220), y - random_range(220, 330), true);
}
for (var _i = 0; _i < array_length(got); _i++) draw_sprite_ext(spr_xmas_ornament, got[_i].col, x + got[_i].dx, y + got[_i].dy, 1, 1, sin(_t * 0.05 + _i) * 8, c_white, 1);
if (!done && _g.xmas.playing)
{
    // How many it still needs, over its foot.
    for (var _i = 0; _i < TREE_NEEDS; _i++)
        draw_sprite_ext(spr_xmas_ornament, _i, x - (TREE_NEEDS - 1) * 13 + _i * 26, y - 22, 0.75, 0.75, 0, (_i < array_length(got)) ? c_white : c_black, (_i < array_length(got)) ? 1 : 0.35);
}
