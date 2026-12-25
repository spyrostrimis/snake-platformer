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
// A golden garland for each ornament: one more row of branches, from the top down.
for (var _i = 0; _i < array_length(got); _i++)
{
    var _long = clamp(got[_i].t / 60, 0, 1);
    var _half = tw * 0.47 * (0.36 + 0.128 * (_i + 1)) * 0.76;
    var _top = y - th * (0.91 - 0.162 * (_i + 1)) - th * 0.052;
    var _beads = 9 + _i * 3;
    for (var _k = 0; _k <= _beads * _long; _k++)
    {
        var _q = _k / _beads * 2 - 1;
        var _bx = x + _q * _half, _by = _top - _q * th * 0.014 + (1 - _q * _q) * th * 0.03;
        draw_set_colour(make_colour_rgb(150, 92, 10));
        draw_circle(_bx, _by, 2.6, false);
        draw_set_colour(((_k * 3 + _t div 8) mod 11 == 0) ? c_white : make_colour_rgb(255, 214, 90));
        draw_circle(_bx, _by, 1.8, false);
    }
}
draw_set_colour(c_white);
for (var _i = 0; _i < array_length(got); _i++)
{
    // (Rolling on its way, then swaying a little.)
    var _o = got[_i];
    var _turn = (_o.t < 60) ? (1 - _o.t / 60) * 300 * sign(_o.x0 - places[_o.place][0] * tw / 2) : 0;
    draw_sprite_ext(spr_xmas_ornament, _o.col, x + _o.dx, y + _o.dy, 1, 1, _turn + sin(_t * 0.04 + _i * 1.3) * 5, c_white, 1);
}
if (!done && _g.xmas.playing)
{
    // How many it still needs, over its foot.
    for (var _i = 0; _i < TREE_NEEDS; _i++)
        draw_sprite_ext(spr_xmas_ornament, _i, x - (TREE_NEEDS - 1) * 13 + _i * 26, y - 22, 0.75, 0.75, 0, (_i < array_length(got)) ? c_white : c_black, (_i < array_length(got)) ? 1 : 0.35);
}
