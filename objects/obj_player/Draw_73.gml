/// The red comic star of a boss's blow (see pow_at), drawn over everything so it's never hidden
/// behind the boss: it's there at once, big, on the spot of the snake that was hit (it goes
/// along as the snake is knocked back), settles, then fades.
if (pow_t <= 0 || hidden) exit;
var _age = pow_time - pow_t;
var _scale = (_age < 5) ? lerp(1.3, 1, _age / 5) : 1;
var _alpha = min(1, pow_t / 6);
var _px = x + pow_dx;
var _py = y + pow_dy;
var _r = 20 * _scale;
var _n = array_length(pow_spikes);

// Three layers of the same jagged star: a yellow burst, the red star, a white-hot middle.
var _layers = [
    [1.3, 0.62, make_colour_rgb(255, 220, 60)],
    [1.0, 0.5, make_colour_rgb(230, 30, 30)],
    [0.38, 0.5, make_colour_rgb(255, 245, 200)],
];
for (var _l = 0; _l < array_length(_layers); _l++)
{
    var _out = _r * _layers[_l][0];
    var _in = _out * _layers[_l][1];
    var _col = _layers[_l][2];
    draw_primitive_begin(pr_trianglefan);
    draw_vertex_colour(_px, _py, _col, _alpha);
    for (var _i = 0; _i <= _n * 2; _i++)
    {
        var _k = _i mod (_n * 2);
        var _len = (_k mod 2 == 0) ? _out * pow_spikes[_k div 2] : _in;
        var _a = pow_angle + _k * 180 / _n;
        draw_vertex_colour(_px + lengthdir_x(_len, _a), _py + lengthdir_y(_len, _a), _col, _alpha);
    }
    draw_primitive_end();
}
