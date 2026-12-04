/// The dragon; while his tail club lies on the ground, it glows: hit it there.
event_inherited();
if (floor(image_index) == 3)
{
    var _tp = tail_point();
    var _a = 0.25 + 0.2 * sin(obj_game.frame * 0.3);
    draw_set_alpha(_a);
    draw_set_colour(make_colour_rgb(255, 240, 120));
    draw_circle(_tp[0], _tp[1], 24, false);
    draw_set_alpha(1);
    draw_set_colour(c_white);
}
