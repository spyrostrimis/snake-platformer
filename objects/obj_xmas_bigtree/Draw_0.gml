var _g = obj_game;
var _all = false;
with (obj_door) if (open) _all = true;
lit = approach(lit, _all ? 1 : 0, 0.015);
draw_sprite(sprite_index, 0, x, y);
if (lit > 0)
{
    draw_sprite_ext(sprite_index, 1, x, y, 1, 1, 0, c_white, lit * (0.8 + 0.2 * sin(_g.frame * 0.1)));
    if (_g.frame mod 5 == 0) part_particles_create_colour(_g.ps, x + random_range(-110, 110), y - random_range(30, 340), _g.pt_spark, make_colour_hsv(irandom(255), 130, 255), 1);
    if (_g.state == "play" && view_current == 0 && _g.frame mod 50 == 0) xmas_firework(x + random_range(-220, 220), y - random_range(260, 420), true);
}
else if (_g.xmas.playing)
{
    var _n = string_length(_g.word), _k = 0;
    for (var _i = 1; _i <= _n; _i++) if (letter_is_guessed(_g.guessed, string_char_at(_g.word, _i))) _k++;
    gpu_set_blendmode(bm_add);
    for (var _i = 0; _i < _k; _i++)
    {
        var _r = _i mod 5, _hw = 40 + _r * 17;
        draw_circle_colour(x + sin(_i * 2.4) * _hw, y - 290 + _r * 60, 11 + 3 * sin(_g.frame * 0.1 + _i), make_colour_hsv((_i * 47) mod 256, 170, 200), c_black, false);
    }
    gpu_set_blendmode(bm_normal);
}
