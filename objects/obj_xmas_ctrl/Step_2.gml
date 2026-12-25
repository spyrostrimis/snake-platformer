/// After the snakes' own moves: the sleigh, the slide, the reindeer's shield, slippery ice; and
/// last, the views (after obj_game set them).
if (obj_game.state == "play")
{
    with (obj_xmas_slide) hold_snakes();
    with (obj_xmas_sled) board();
    with (obj_xmas_dreadnose) hold_shield();

    // Slippery ice: the snakes speed up, slow down and turn only a little at a time on it, by giving
    // back most of what they changed; a wall, a jump, a boost or a hit still counts at once.
    with (obj_player)
    {
        if (remote) continue;       // (online: the other PC does its own)
        if (!variable_instance_exists(id, "xmas_vx")) xmas_vx = vx;
        var _on_ice = false;
        if (on_ground && hit_wall == 0 && boost_t == 0 && invuln < 100 && !ball)
            with (obj_xmas_ice) if (point_in_rectangle(other.x, other.y, x, y, x + 32 * image_xscale, y + 32 * image_yscale)) _on_ice = true;
        if (_on_ice)
        {
            vx = approach(xmas_vx, vx, 0.09);
            if (abs(vx) > 1 && obj_game.frame mod 9 == 0) part_particles_create_colour(obj_game.ps, x - sign(vx) * 8, y + hh, obj_game.pt_spark, make_colour_rgb(200, 240, 255), 1);
        }
        xmas_vx = vx;
    }
}
views_step();
