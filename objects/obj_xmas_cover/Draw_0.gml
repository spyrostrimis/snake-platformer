if (hide <= 0) exit;
var _tx = floor(x / TILE), _ty = floor(y / TILE);
for (var _x = _tx; _x < _tx + cover_w; _x++) for (var _y = _ty; _y < _ty + cover_h; _y++)
{
    var _t = tile_at(_x * TILE + 16, _y * TILE + 16);
    if (is_blocking(_t)) continue;
    // Snow on top where there is a bar to walk on, earth elsewhere (as in auto_tile).
    var _k = (_t == T_ONEWAY) ? 1 : (((_x * 7 + _y * 3) mod 2 == 0) ? 2 : 3);
    draw_sprite_part_ext(spr_xmas_tiles, 0, _k * TILE, 0, TILE, TILE, _x * TILE, _y * TILE, 1, 1, c_white, hide);
}
