/// The snow slide at the start of Winter Wonderland. Its Creation Code (in the room) has the
/// height of the snow every `step` pixels from here on: step = 16; ys = [...]. The Collision
/// layer has steps just under it; here the snow is drawn smooth, and snakes stand on it (and
/// slip down it).
depth = layer_get_depth(layer_get_id("Instances")) + 350;      // behind the trees, in front of the ground
x2 = x + (array_length(ys) - 1) * step;

/// The height of the snow at _px.
surface = function(_px)
{
    var _k = clamp((_px - x) / step, 0, array_length(ys) - 1);
    var _i = min(floor(_k), array_length(ys) - 2);
    return lerp(ys[_i], ys[_i + 1], _k - _i);
};

/// How steep it is at _px: how much lower the snow gets in one pixel to the right.
steep = function(_px) { return (surface(_px + 12) - surface(_px - 12)) / 24; };

/// Keeps the snakes that aren't on the sleigh on top of the snow; it's too slippery to climb.
/// (Called by obj_xmas_ctrl after the snakes' own moves.)
hold_snakes = function()
{
    with (obj_player)
    {
        if (remote || x <= other.x || x >= other.x2 || xmas_seat_of(id) != noone) continue;
        var _y = other.surface(x);
        if (y + hh < _y - 1) continue;
        y = _y - hh;
        if (vy > 0) vy = 0;
        on_ground = true;
        var _s = other.steep(x);
        if (_s > 0.12) vx = max(vx, approach(vx, 7, 0.5 + _s));
    }
};
