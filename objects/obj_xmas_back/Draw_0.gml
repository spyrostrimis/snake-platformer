/// Winter Wonderland's night sky, behind the mountains: stars, a big moon and northern lights.
/// It hardly moves with the camera, and draws only what the view shows.
var _cam = view_camera[view_current];
var _cx = camera_get_view_x(_cam), _cy = camera_get_view_y(_cam);
var _cw = camera_get_view_width(_cam), _ch = camera_get_view_height(_cam);
var _t = obj_game.frame;

for (var _i = 0; _i < 70; _i++)
{
    var _sx = _cx + (((_i * 197.3 - _cx * 0.03) mod _cw) + _cw) mod _cw;
    var _sy = _cy + (_i * 83.7) mod (_ch * 0.8);
    draw_set_alpha(0.35 + 0.45 * abs(sin(_t * 0.02 + _i * 1.7)));
    draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
    draw_circle(_sx, _sy, (_i mod 7 == 0) ? 1.6 : 0.8, false);
}

// The northern lights: three waving curtains.
gpu_set_blendmode(bm_add);
for (var _k = 0; _k < 3; _k++)
{
    var _col = [make_colour_rgb(40, 230, 150), make_colour_rgb(70, 140, 255), make_colour_rgb(200, 80, 230)][_k];
    draw_primitive_begin(pr_trianglestrip);
    for (var _i = 0; _i <= 32; _i++)
    {
        var _q = _i / 32;
        var _w = _q * 9 + _cx * 0.0008 + _k * 2;
        var _y = _cy + _ch * (0.16 + _k * 0.09) + sin(_w + _t * 0.012) * 16 + sin(_w * 2.3 - _t * 0.017) * 9;
        var _a = 0.2 + 0.12 * sin(_w * 1.7 + _t * 0.02);
        draw_vertex_colour(_cx + _q * _cw, _y - _ch * 0.2, _col, 0);
        draw_vertex_colour(_cx + _q * _cw, _y + 18, _col, _a);
    }
    draw_primitive_end();
}
gpu_set_blendmode(bm_normal);

// The widest views (the wyverns' sky) see past the foot of the snowy hills: more snow there.
// (Online, the one view is higher, so it sees past it sooner.)
if (_cw > (obj_game.split_on ? SPLIT_VIEW_W * 1.55 : 860))
{
    draw_set_alpha(1);
    draw_set_colour(make_colour_rgb(198, 220, 248));
    draw_rectangle(_cx - 8, _cy + _ch * (obj_game.split_on ? 0.72 : 0.54), _cx + _cw + 8, _cy + _ch + 8, false);
}

// The moon, with a tiny sleigh crossing it now and then.
var _mx = _cx + _cw * 0.8 - (_cx * 0.01) mod (_cw * 0.5), _my = _cy + _ch * 0.24;
draw_set_alpha(0.12);
draw_set_colour(make_colour_rgb(255, 250, 210));
draw_circle(_mx, _my, 46, false);
draw_set_alpha(1);
draw_circle(_mx, _my, 32, false);
draw_set_colour(make_colour_rgb(232, 222, 176));
draw_circle(_mx - 10, _my - 8, 6, false);
draw_circle(_mx + 12, _my + 6, 8, false);
draw_circle(_mx - 4, _my + 16, 4, false);
var _s = (_t mod 1300) - 100;
if (_s < 200) draw_sprite_ext(spr_xmas_sleigh, (_t div 8) mod 2, _mx - 90 + _s * 0.9, _my + 6 - sin(_s * 0.02) * 10, 0.22, 0.22, 8, c_black, clamp(min(_s + 60, 200 - _s) / 40, 0, 1));
draw_set_colour(c_white);
draw_set_alpha(1);
