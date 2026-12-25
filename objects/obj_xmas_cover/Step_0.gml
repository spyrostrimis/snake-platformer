var _inside = false;
with (obj_player)
{
    if (!remote && x > other.x && x < other.x + other.cover_w * TILE && y > other.y + 2 && y < other.y + other.cover_h * TILE) _inside = true;
}
hide = clamp(hide + (_inside ? -0.07 : 0.04), 0, 1);
