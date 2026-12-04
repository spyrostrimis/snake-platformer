if (squash > 0) squash--;
image_index = (squash > 0) ? 1 : 0;
if (falling)
{
    // Tumbling down until it lands on something: then it's a big spring.
    var _g = obj_game;
    fall_vy = min(fall_vy + 0.45, 9);
    x += fall_vx;
    y += fall_vy;
    if (fall_vy > 0)
    {
        var _t = tile_at(x, y);
        if (is_blocking(_t) || (_t == T_ONEWAY && y - floor(y / TILE) * TILE < 10))
        {
            y = floor(y / TILE) * TILE;
            falling = false;
            dropped = true;
            spring_power = 19;
            squash = 12;
            _g.play_sfx(_g.sfx.spring);
            _g.burst(x, y - 6, c_white, 10);
            _g.say("THE SPRING IS DOWN: BOUNCE UP ON IT!", 150);
        }
    }
    if (y > _g.lvl_h * TILE) instance_destroy();
}
