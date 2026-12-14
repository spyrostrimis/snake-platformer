var _t = obj_game.frame * 0.02 + seed;
// The flock itself drifts lazily round its home...
x = home_x + sin(_t * 0.7) * 26;
y = home_y + sin(_t * 0.9 + 1) * 14;
// ...and each fly loops about the flock, blinking.
for (var _i = 0; _i < count; _i++)
{
    var _k = _t * (1 + _i * 0.13) + _i * 2.1;
    fx[_i] = x + sin(_k * 1.3) * (22 + _i * 4) + cos(_k * 0.7) * 10;
    fy[_i] = y + cos(_k * 1.7) * (12 + _i * 2) + sin(_k * 0.5) * 6;
    fa[_i] = 0.45 + 0.55 * max(0, sin(_k * 3 + _i));
}
