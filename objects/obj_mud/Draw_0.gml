var _g = obj_game;
var _cam = view_camera[view_current];
var _cx = camera_get_view_x(_cam);
var _cy = camera_get_view_y(_cam);
var _tx1 = max(0, floor(_cx / TILE));
var _tx2 = min(_g.lvl_w - 1, floor((_cx + camera_get_view_width(_cam)) / TILE));
var _ty1 = max(0, floor(_cy / TILE));
var _ty2 = min(_g.lvl_h - 1, floor((_cy + camera_get_view_height(_cam)) / TILE));
var _t = _g.frame;
var _deep = make_colour_rgb(70, 52, 44);
var _top = make_colour_rgb(142, 112, 78);
var _shine = make_colour_rgb(210, 190, 150);
// The mud: thick and nearly opaque, with a slow, lumpy surface.
draw_primitive_begin(pr_trianglelist);
for (var _x = _tx1; _x <= _tx2; _x++)
{
    for (var _y = _ty1; _y <= _ty2; _y++)
    {
        if (!_g.mud[_x][_y]) continue;
        var _px = _x * TILE;
        var _py = _y * TILE;
        var _y1 = _py, _y2 = _py, _c = _deep;
        if (_y == 0 || !_g.mud[_x][_y - 1])
        {
            _y1 = _py + 3 + sin(_px * 0.13 + _t * 0.03) * 1.5;
            _y2 = _py + 3 + sin((_px + 32) * 0.13 + _t * 0.03) * 1.5;
            _c = _top;
        }
        draw_vertex_colour(_px, _y1, _c, 0.94);
        draw_vertex_colour(_px + 32, _y2, _c, 0.94);
        draw_vertex_colour(_px, _py + 32, _deep, 0.97);
        draw_vertex_colour(_px + 32, _y2, _c, 0.94);
        draw_vertex_colour(_px + 32, _py + 32, _deep, 0.97);
        draw_vertex_colour(_px, _py + 32, _deep, 0.97);
    }
}
draw_primitive_end();
// The surface: a glint along the top, and bubbles that swell and pop.
for (var _x = _tx1; _x <= _tx2; _x++)
{
    for (var _y = _ty1; _y <= _ty2; _y++)
    {
        if (!_g.mud[_x][_y] || (_y > 0 && _g.mud[_x][_y - 1])) continue;
        var _px = _x * TILE;
        var _sy = _y * TILE + 3 + sin(_px * 0.13 + _t * 0.03) * 1.5;
        draw_set_alpha(0.5);
        draw_line_width_colour(_px, _sy, _px + 32, _sy + sin((_px + 32) * 0.13 + _t * 0.03) * 1.5 - sin(_px * 0.13 + _t * 0.03) * 1.5, 1.5, _shine, _shine);
        var _ph = (_t + _x * 37) mod 150;
        if (_ph < 60)
        {
            var _r = 1 + _ph / 60 * 5;
            draw_set_alpha(0.85);
            draw_circle_colour(_px + 10 + (_x * 13) mod 14, _sy, _r, _top, _deep, false);
            draw_set_alpha(0.6);
            draw_circle_colour(_px + 9 + (_x * 13) mod 14, _sy - _r * 0.4, _r * 0.3, _shine, _shine, false);
        }
    }
}
draw_set_alpha(1);
