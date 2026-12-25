var _t = obj_game.frame;
if (opened)
{
    draw_sprite(sprite_index, 2, x, y);
    // The message stays written in the cloud under the present (the HUD letters would hide it above).
    xmas_rainbow_text(x, y + 22, "MY PRESENT IS YOU", 0.55, open_t div 7);
    exit;
}
if (locked)
{
    // Frozen in a block of ice.
    draw_sprite(sprite_index, 0, x, y);
    draw_set_alpha(0.45);
    draw_set_colour(make_colour_rgb(150, 220, 255));
    draw_roundrect(x - 54, y - 100, x + 54, y, false);
    draw_set_alpha(0.9);
    draw_set_colour(c_white);
    draw_roundrect(x - 54, y - 100, x + 54, y, true);
    draw_line_width(x - 44, y - 90, x - 20, y - 90, 3);
    draw_line_width(x - 44, y - 90, x - 44, y - 66, 3);
    draw_set_alpha(1);
    exit;
}
gpu_set_blendmode(bm_add);
draw_circle_colour(x, y - 50, 76 + sin(_t * 0.1) * 8, make_colour_rgb(110, 90, 20), c_black, false);
gpu_set_blendmode(bm_normal);
var _hop = (_t mod 50 < 24) ? abs(sin(_t * 0.4)) * 5 : 0;
draw_sprite(sprite_index, (_hop > 2) ? 1 : 0, x, y - _hop);
hud_text(x, y - 124 + sin(_t * 0.1) * 3, "OPEN ME!", 0.42, fa_center, make_colour_rgb(255, 230, 110));
