var _s = (t < 0) ? clamp((t + 90) / 90, 0, 1) : 1;
if (_s > 0) draw_sprite_ext(sprite_index, 0, x + ((t > 0) ? random_range(-2, 2) : 0), y - 22 * (1 - _s), _s, _s, 0, c_white, 1);
