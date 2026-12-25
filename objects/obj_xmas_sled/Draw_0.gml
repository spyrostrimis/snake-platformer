draw_sprite_ext(sprite_index, 0, x, y, 1, 1, angle, c_white, 1);
if (state == "wait" && seated() < 2 && obj_game.state == "play") hud_text(x, y - 112 + sin(obj_game.frame * 0.08) * 4, string(seated()) + "/2", 0.5, fa_center, make_colour_rgb(255, 230, 110));
