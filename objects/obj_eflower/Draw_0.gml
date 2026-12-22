/// The ember flower (her art faces right, her roots at the bottom of the sprite): she reddens as
/// her anger grows, and shakes when she's about to throw.
var _f = pose();
var _a = anger_shown();
var _shake = (_f == 2) ? sin(obj_game.frame * 1.7) * 1.5 : 0;
draw_sprite_ext(sprite_index, _f, x + art_dx + _shake, y + art_dy, facing, 1, 0, merge_colour(c_white, make_colour_rgb(255, 120, 90), _a), 1);
