var _g = obj_game;
if (_g.state != "play") exit;
vy = min(vy + 0.22, 7);
y += vy;
image_angle = sin(_g.frame * 0.2) * 14;
var _me = id, _done = false;
if (!net_mirror()) with (obj_xmas_bigtree)
{
    if (done) break;
    if (covers(_me.x, _me.y + 4, 2)) { hang(_me.x, _me.y, _me.image_index, _me.by); _done = true; }
}
if (!_done)
{
    if (!is_blocking(tile_at(x, y + 30))) exit;
    // Missed the tree.
    xmas_sfx("glass");
    part_particles_create_colour(_g.ps, x, y + 20, _g.pt_rock, make_colour_rgb(255, 200, 120), 12);
    _g.burst(x, y + 20, make_colour_hsv(irandom(255), 160, 255), 14);
    xmas_say("CRASH! IT HAS TO FALL ON THE TREE!", 90);
}
instance_destroy();
