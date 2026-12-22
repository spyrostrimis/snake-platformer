/// Draw End: over everything in the world, once per view.
/// Developer option "Show collision boxes": the real boxes the game checks. The picture of a
/// thing can be bigger or smaller than its box.
///   green   the snakes and their partner (hw, hh in their Create event)
///   red     creatures and bosses that hurt (hw, hh); yellow: safe to touch now; grey: can't be touched
///   orange  what bosses and creatures throw (obj_hazard's touch_box)
///   cyan    items, and the blue lights (each light's own box)
///   ground  the Collision layer: white solid, green one-way (its top edge), red spikes or lava
/// Attacks that only last a moment (a claw, a tail swipe, a tongue) have no box here.
if (!settings.show_boxes || array_length(pl) == 0 || !(state == "play" || state == "paused" || state == "clear")) exit;

var _cam = view_camera[view_current];
var _cx = camera_get_view_x(_cam);
var _cy = camera_get_view_y(_cam);
var _x1 = max(0, floor(_cx / TILE)), _x2 = min(lvl_w - 1, floor((_cx + camera_get_view_width(_cam)) / TILE));
var _y1 = max(0, floor(_cy / TILE)), _y2 = min(lvl_h - 1, floor((_cy + camera_get_view_height(_cam)) / TILE));
var _red = make_colour_rgb(255, 70, 70);
var _same = function(_ax, _ay, _spk) { var _n = grid_type(_ax, _ay); return _spk ? _n == T_SPIKES : is_blocking(_n); };
for (var _tx = _x1; _tx <= _x2; _tx++)
{
    for (var _ty = _y1; _ty <= _y2; _ty++)
    {
        var _t = grid[_tx][_ty];
        if (_t == T_EMPTY) continue;
        if (_t == T_ONEWAY)
        {
            draw_set_colour(c_lime);
            draw_rectangle(_tx * TILE, _ty * TILE, _tx * TILE + TILE, _ty * TILE + 3, false);
        }
        else
        {
            // Filled lightly, with a line only where the ground ends (or turns into spikes).
            var _gx = _tx * TILE, _gy = _ty * TILE, _spike = _t == T_SPIKES;
            draw_set_colour(_spike ? _red : c_white);
            draw_set_alpha(_spike ? 0.35 : 0.12);
            draw_rectangle(_gx, _gy, _gx + TILE, _gy + TILE, false);
            draw_set_alpha(1);
            if (!_same(_tx, _ty - 1, _spike)) draw_rectangle(_gx, _gy, _gx + TILE, _gy + 2, false);
            if (!_same(_tx, _ty + 1, _spike)) draw_rectangle(_gx, _gy + TILE - 2, _gx + TILE, _gy + TILE, false);
            if (!_same(_tx - 1, _ty, _spike)) draw_rectangle(_gx, _gy, _gx + 2, _gy + TILE, false);
            if (!_same(_tx + 1, _ty, _spike)) draw_rectangle(_gx + TILE - 2, _gy, _gx + TILE, _gy + TILE, false);
        }
    }
}

// (An item is taken when the snake's middle is within PICKUP_X, PICKUP_Y of it: the same as
// the snake's box touching this one.)
with (obj_pickup) if (!grabbed && can_take()) draw_hit_box(x, y, PICKUP_X - 10, PICKUP_Y - 12, c_aqua);
with (obj_enemy)
{
    if (object_index == obj_fireflies)
    {
        for (var _i = 0; _i < count; _i++) draw_hit_box(fx[_i] + light_box.dx, fy[_i] + light_box.dy, light_box.hw, light_box.hh, c_aqua);
        continue;
    }
    draw_hit_box(x, y, hw, hh, is_harmless() ? c_gray : (gentle() ? c_yellow : _red));
}
with (obj_hazard)
{
    var _b = touch_box();
    draw_hit_box(x, y, _b[0], _b[1], c_orange);
}
with (obj_player) if (!hidden) draw_hit_box(x, y, hw, hh, c_lime);
with (obj_buddy) draw_hit_box(x, y, hw, hh, c_lime);
draw_set_colour(c_white);
