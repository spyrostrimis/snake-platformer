/// The glowing crack, and the drop swelling before it falls.
var _g = obj_game;
var _c = (_g.frame + phase) mod period;
var _glow = 0.6 + 0.4 * sin(_g.frame * 0.1 + phase);
draw_set_colour(make_colour_rgb(255, 120, 30));
draw_set_alpha(0.5 * _glow);
draw_ellipse(x - 12, y - 3, x + 12, y + 4, false);
draw_set_alpha(1);
draw_set_colour(make_colour_rgb(255, 200, 80));
draw_line_width(x - 8, y, x + 8, y + 1, 2);
draw_set_colour(c_white);
if (_c > period - 45) draw_sprite_ext(spr_lavadrop, 0, x, y + 6, (_c - (period - 45)) / 45, (_c - (period - 45)) / 45, 0, c_white, 1);
