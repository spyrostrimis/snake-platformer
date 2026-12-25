var _f = (parry_t > 0) ? ((parry_t > 27) ? 3 : 4) : [0, 1, 2, 1][(t div 7) mod 4];
if (!flee) draw_sprite_ext(spr_xmas_ornament, col, x, y + 32, 1, 1, sin(t * 0.09) * 12, c_white, 1);
draw_sprite_ext(sprite_index, _f, x, y, dir, 1, sin(t * 0.04) * 4 * dir, c_white, 0.96);
if (t mod 9 == 0) part_particles_create_colour(obj_game.ps, x - dir * 40, y + random_range(-10, 20), obj_game.pt_spark, make_colour_rgb(190, 235, 255), 1);
if (quote_t > 0) speech_bubble(x, y - 58, quote, make_colour_rgb(30, 90, 150));
else if (flee) speech_bubble(x, y - 58, "HMPH!", make_colour_rgb(30, 90, 150));
