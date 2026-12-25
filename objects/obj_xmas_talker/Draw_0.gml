/// (A snowman bobs a little while he talks.)
var _near = false;
with (obj_player) if (abs(x - other.x) < other.reach && abs(y - other.y + 20) < 110) _near = true;
var _sway = (_near && sprite_index != spr_xmas_sign) ? 1 + sin(obj_game.frame * 0.2) * 0.04 : 1;
draw_sprite_ext(sprite_index, 0, x, y, image_xscale / _sway, image_yscale * _sway, 0, c_white, 1);
if (_near) speech_bubble(x, y - sprite_height - 2, lines[(obj_game.frame div 130) mod array_length(lines)], make_colour_rgb(60, 40, 110));
