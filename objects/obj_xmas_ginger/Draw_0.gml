draw_sprite_ext(sprite_index, on_ground ? (obj_game.frame div 6) mod 2 : 0, x, y, facing, 1, on_ground ? sin(obj_game.frame * 0.5) * 4 : 0, c_white, 1);
var _p = instance_nearest(x, y, obj_player);
if (_p != noone && point_distance(x, y, _p.x, _p.y) < 150) speech_bubble(x, y - 24, line, make_colour_rgb(120, 60, 20));
