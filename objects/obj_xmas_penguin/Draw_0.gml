if (slide_t > 0) draw_sprite_ext(sprite_index, 2, x, y + 4, facing, 1, 0, c_white, 1);
else draw_sprite_ext(sprite_index, (obj_game.frame div 12) mod 2, x, y - 1, facing, 1, 0, c_white, 1);
