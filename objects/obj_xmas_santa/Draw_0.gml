draw_sprite_ext(sprite_index, image_index, x, y, 1, 1, sin(t * 0.05 + 1.5) * 4, c_white, 1);
if (t > 55 && t < 170) speech_bubble(x - 40, y - 44, "HO HO HO!", make_colour_rgb(200, 30, 50));
