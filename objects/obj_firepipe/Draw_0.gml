/// The pipe; sparks at its nozzle as a warning; then the jet of fire, flickering.
var _g = obj_game;
var _c = (_g.frame + phase) mod period;
draw_sprite_ext(sprite_index, image_index, x, y, dir, 1, 0, c_white, 1);
var _nx = x + dir * 18;
if (_c < PIPE_WARN && _c > 8 && (_g.frame div 3) mod 2 == 0)
{
    draw_set_colour(make_colour_rgb(255, 200, 80));
    for (var _k = 0; _k < 3; _k++) draw_circle(_nx + dir * random(10), y + random_range(-6, 6), 1.5 + random(1.5), false);
    draw_set_colour(c_white);
}
if (_c >= PIPE_WARN && _c < PIPE_WARN + PIPE_FIRE)
{
    // It grows out fast, holds, and dies down at the end.
    var _k = _c - PIPE_WARN;
    var _l = len * TILE * min(1, _k / 8) * ((_k > PIPE_FIRE - 10) ? (PIPE_FIRE - _k) / 10 : 1);
    var _n = ceil(_l / 40);
    for (var _i = 0; _i < _n; _i++)
    {
        var _sc = (_i == _n - 1) ? 0.7 : 1;
        draw_sprite_ext(spr_flame, (_g.frame div 4 + _i) mod 2, _nx + dir * _i * 40, y, dir * _sc, _sc, 0, c_white, 1);
    }
}
