/// The ivy hangs from (x, y); shaking while it's coiled to lash.
var _f = floor(image_index);
var _shake = (_f == 2) ? sin(obj_game.frame * 1.9) * 1.2 : 0;
draw_sprite_ext(sprite_index, _f, x + _shake, y, facing, 1, sin((obj_game.frame + t) * 0.03) * ((_f <= 1) ? 3 : 0), c_white, 1);
