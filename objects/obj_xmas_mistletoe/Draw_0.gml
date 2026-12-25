draw_sprite_ext(sprite_index, 0, x, y, 1, 1, sin(obj_game.frame * 0.04 + x) * 8, c_white, 1);
if (kissed) draw_sprite_ext(spr_heart, 0, x, y + 58 + sin(obj_game.frame * 0.08) * 3, 1.2, 1.2, 0, c_white, 0.9);
else if (near_t > 0) hud_text(x, y + 46, "...", 0.5, fa_center, make_colour_rgb(255, 130, 170));
