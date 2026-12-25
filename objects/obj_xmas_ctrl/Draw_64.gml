/// The online room's Christmas part; and MY PRESENT IS YOU, across both snakes' screens (laid out in
/// 640 x 360, like the game's HUD).
if (obj_game.state == "online")
{
    matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 1));
    xmas_net_draw_room();
    matrix_set(matrix_world, matrix_build_identity());
    exit;
}
if (finale_t <= 0 || (obj_game.state != "play" && obj_game.state != "paused")) exit;
matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 2, 2, 1));
var _shown = (finale_len - finale_t) div 7;
var _a = min(1, finale_t / 60);
for (var _k = 0; _k < (obj_game.split_on ? 2 : 1); _k++)
{
    var _y = _k * 180 + 66;
    draw_set_alpha(0.35 * _a);
    draw_set_colour(make_colour_rgb(20, 10, 50));
    draw_roundrect(90, _y - 10, 550, _y + 44, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
    xmas_rainbow_text(320, _y, "MY PRESENT IS YOU", 0.95, _shown, _a);
    var _s = 0.9 + 0.2 * sin(obj_game.frame * 0.15);
    draw_sprite_ext(spr_heart, 0, 72, _y + 16, 1.6 * _s, 1.6 * _s, 0, c_white, _a);
    draw_sprite_ext(spr_heart, 0, 568, _y + 16, 1.6 * _s, 1.6 * _s, 0, c_white, _a);
}
matrix_set(matrix_world, matrix_build_identity());
