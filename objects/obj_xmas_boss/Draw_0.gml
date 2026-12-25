/// Drawn from his feet up, at the size that's left of him; rolling, he turns.
var _flash = flash_white();
if (_flash) gpu_set_fog(true, c_white, 0, 0);
var _wob = (state == "dizzy") ? sin(obj_game.frame * 0.12) * 5 : 0;
if (state == "roll" && active)
{
    // (The ball in his picture has its middle 14 below the origin.)
    var _s = 0.66 * size;
    draw_sprite_ext(sprite_index, 7, x - lengthdir_x(14 * _s, roll_a - 90), y - lengthdir_y(14 * _s, roll_a - 90), _s, _s, roll_a, c_white, 1);
}
else draw_sprite_ext(sprite_index, image_index, x, y, facing * size, size, _wob, c_white, 1);
if (_flash) gpu_set_fog(false, c_white, 0, 0);
if (!active && obj_game.state == "play") speech_bubble(x, y - 88 * size, (obj_game.frame div 60) mod 2 == 0 ? "ZZZ..." : "ZZZ... CARROTS...", make_colour_rgb(60, 90, 160));
else if (quote_t > 0) speech_bubble(x, y - hh - 8, quote, make_colour_rgb(40, 70, 150));
