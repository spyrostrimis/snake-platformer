/// The ember flower (her art faces right, her roots at the bottom of the sprite), shaking while
/// she's angry.
var _f = floor(image_index);
var _shake = (_f == 2) ? sin(obj_game.frame * 1.7) * 1.5 : 0;
draw_sprite_ext(sprite_index, _f, x + _shake, y + 26, facing, 1, 0, c_white, 1);
