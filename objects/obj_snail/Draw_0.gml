/// The snail (its art faces right, the bottom of the sprite on the floor).
var _f = floor(image_index);
var _pop = (_f == 2) ? 1 + 0.06 * sin(obj_game.frame * 0.8) : 1;
draw_sprite_ext(sprite_index, _f, x, y + hh, facing * _pop, _pop, 0, c_white, 1);
