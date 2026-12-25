/// The snow, as far as the view shows: a white top, a blue shadow under it, then frozen earth
/// down over the steps of the ground tiles.
var _cam = view_camera[view_current];
var _l = camera_get_view_x(_cam) - step, _r = _l + camera_get_view_width(_cam) + step * 2;
if (_r < x || _l > x2) exit;
var _i1 = clamp(floor((_l - x) / step), 0, array_length(ys) - 1), _i2 = clamp(ceil((_r - x) / step), 0, array_length(ys) - 1);
var _earth = make_colour_rgb(44, 70, 132), _snow = make_colour_rgb(246, 251, 255), _shade = make_colour_rgb(143, 189, 236);
// Each band: from, to (below the surface), its colours, how solid it is at the bottom.
var _bands = [[14, 74, _earth, _earth, 1], [74, 92, _earth, _earth, 0], [14, 48, _earth, _earth, 1], [10, 24, _shade, _shade, 1], [0, 17, c_white, _snow, 1]];
for (var _b = 0; _b < 5; _b++)
{
    var _k = _bands[_b];
    draw_primitive_begin(pr_trianglestrip);
    for (var _i = _i1; _i <= _i2; _i++)
    {
        var _x = x + _i * step;
        var _drip = (_b >= 3) ? sin(_i * 1.7) * 3 : 0;
        // (The deeper earth fades out towards both ends, into the normal ground.)
        var _a = (_b < 2) ? clamp(min(_i - 2, array_length(ys) - 1 - _i) / 12, 0, 1) : 1;
        draw_vertex_colour(_x, ys[_i] + _k[0], _k[2], _a);
        draw_vertex_colour(_x, ys[_i] + _k[1] + _drip, _k[3], _k[4] * _a);
    }
    draw_primitive_end();
}
