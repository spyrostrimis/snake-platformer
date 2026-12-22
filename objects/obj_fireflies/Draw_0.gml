// The lights: bright blue-white specks (their shine is added by obj_darkness), bigger as the
// circle closes.
var _r = 2 + heat() * 1.5;
for (var _i = 0; _i < count; _i++)
{
    draw_set_alpha(fa[_i]);
    draw_circle_colour(fx[_i], fy[_i], _r, c_white, make_colour_rgb(120, 200, 255), false);
}
draw_set_alpha(1);
