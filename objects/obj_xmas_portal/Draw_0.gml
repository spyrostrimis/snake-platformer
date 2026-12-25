if (grown <= 0) exit;
var _t = obj_game.frame;
gpu_set_blendmode(bm_add);
draw_circle_colour(x, y - 46, (66 + sin(_t * 0.08) * 6) * grown, make_colour_rgb(30, 60, 110), c_black, false);
gpu_set_blendmode(bm_normal);
draw_sprite_ext(sprite_index, (_t div 6) mod 4, x, y, grown, grown, 0, c_white, 1);
if (grown >= 1) hud_text(x, y - 116, "BACK DOWN", 0.36, fa_center, make_colour_rgb(170, 230, 255));
