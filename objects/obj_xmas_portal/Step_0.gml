var _g = obj_game;
if (_g.state != "play" || !growing) exit;
if (grown < 1)
{
    grown = min(1, grown + 0.025);
    part_particles_create_colour(_g.ps, x + random_range(-34, 34), y - random(90), _g.pt_spark, make_colour_rgb(140, 220, 255), 2);
    exit;
}
if (!instance_exists(obj_xmas_home)) exit;
var _door = id;
with (obj_player)
{
    if (remote || hidden || abs(x - _door.x) > 16 || abs(y - (_door.y - 30)) > 46) continue;
    if (sling != "" && sling != "call") sling_end();
    if (snug != "" && snug != "call") snug_end();
    _g.burst(x, y, make_colour_rgb(140, 220, 255), 26);
    x = obj_xmas_home.x + pid * 30;
    y = obj_xmas_home.y - hh - 1;
    vx = 0;
    vy = 0;
    ball = false;
    boost_t = 0;
    invuln = max(invuln, 60);
    reset_body();
    // It carries on from here, and its view is there at once.
    stats.checkpoint_x = x;
    stats.checkpoint_y = y;
    if (xmas_net_joiner()) _g.net_event({ t: "flag", x: x, y: y });
    stats.cam_x = x - SPLIT_VIEW_W / 2;
    stats.cam_y = y - SPLIT_VIEW_H / 2;
    _g.burst(x, y, make_colour_rgb(140, 220, 255), 26);
    xmas_sfx("magic");
    _g.say("BACK IN WINTER WONDERLAND!", 110, stats);
}
