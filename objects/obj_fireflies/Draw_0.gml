// The flies: bright blue-white specks (their glow is added by obj_darkness).
for (var _i = 0; _i < count; _i++)
{
    draw_set_alpha(fa[_i]);
    draw_circle_colour(fx[_i], fy[_i], 2, c_white, make_colour_rgb(120, 200, 255), false);
}
draw_set_alpha(1);
