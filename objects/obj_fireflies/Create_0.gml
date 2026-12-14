/// A flock of fireflies drifting round its home: a pool of soft blue light in the dark swamp
/// (obj_darkness cuts the light and adds the glow, see light_cut and glow). Harmless scenery,
/// timed by the game's frame so both PCs see the same.
home_x = x;
home_y = y;
seed = (x * 7 + y * 3) mod 1000;
count = 7;
fx = array_create(count, x);
fy = array_create(count, y);
fa = array_create(count, 1);

/// Lights up the dark around the flock (drawn into the darkness surface, offset by the view).
light_cut = function(_cx, _cy)
{
    draw_sprite_ext(spr_light, 0, x - _cx, y - _cy, 1.5, 1.5, 0, c_white, 0.75);
    for (var _i = 0; _i < count; _i++) draw_sprite_ext(spr_light, 0, fx[_i] - _cx, fy[_i] - _cy, 0.35, 0.35, 0, c_white, fa[_i]);
};

/// The blue glow (drawn additively, in the world).
glow = function()
{
    var _blue = make_colour_rgb(60, 150, 255);
    draw_sprite_ext(spr_light, 0, x, y, 1.3, 1.3, 0, make_colour_rgb(20, 60, 120), 0.45);
    for (var _i = 0; _i < count; _i++) draw_sprite_ext(spr_light, 0, fx[_i], fy[_i], 0.22, 0.22, 0, _blue, fa[_i]);
};
