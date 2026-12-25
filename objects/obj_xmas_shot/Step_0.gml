var _g = obj_game;
if (_g.state != "play") exit;
vy += CANNON_GRAVITY;
x += vx;
y += vy;
image_angle += vx * 3;
if (_g.frame mod 2 == 0) part_particles_create_colour(_g.ps, x, y, _g.pt_spark, hostile ? make_colour_rgb(255, 90, 90) : c_white, 1);
if (net_mirror())
{
    // Online, the joiner's copy the host's, and only hit the joiner's snake.
    net_tx += vx;
    net_ty += vy;
    x = lerp(x, net_tx, 0.3);
    y = lerp(y, net_ty, 0.3);
    if (sent_t > 0) { sent_t--; exit; }
    var _me = _g.pl[_g.my_pid].inst;
    if (!hostile || !instance_exists(_me) || _me.hidden) exit;
    if (abs(_me.x - x) >= _me.hw + 12 || abs(_me.y - y) >= _me.hh + 12) exit;
    if (_me.parry_up())
    {
        _me.parry_block(x, y);
        sent_t = 40;
        _g.net_event({ t: "xparry", i: xid });
        exit;
    }
    var _x = x, _id = id;
    with (_me) take_hit((x >= _x) ? 1 : -1, _id);
    part_particles_create(_g.ps, x, y, _g.pt_dust, 10);
    _g.xmas.shots_gone[$ string(xid)] = true;
    _g.net_event({ t: "xhit", i: xid });
    instance_destroy();
    exit;
}
if (--life <= 0 || is_blocking(tile_at(x, y + 8)) || y > _g.lvl_h * TILE)
{
    part_particles_create(_g.ps, x, y, _g.pt_dust, 8);
    instance_destroy();
    exit;
}

if (hostile)
{
    var _hit = noone;
    with (obj_player) if (!remote && _hit == noone && abs(x - other.x) < hw + 12 && abs(y - other.y) < hh + 12) _hit = id;
    if (_hit == noone) exit;
    // (These come from above, where a short tail doesn't reach round to: the shield counts from
    // every side here, only the timing matters.)
    if (_hit.parry_up())
    {
        // Parried: back to the wyverns.
        _hit.parry_block(x, y);
        send_back(_hit);
        exit;
    }
    var _x = x, _id = id;
    with (_hit) take_hit((x >= _x) ? 1 : -1, _id);
    part_particles_create(_g.ps, x, y, _g.pt_dust, 10);
    instance_destroy();
    exit;
}

var _shot = id;
with (obj_xmas_wyvern)
{
    if (flee) continue;
    // Close by: does it see it coming? (It decides once.)
    if (point_distance(x, y, _shot.x, _shot.y) < 190 && !array_contains(_shot.judged, id))
    {
        array_push(_shot.judged, id);
        guard(_shot);
    }
    if (abs(x - _shot.x) > 56 || abs(y - _shot.y) > 40) continue;
    if (parry_t > 0) bat_back(_shot);
    else
    {
        drop_it(stats_of(_shot.by));
        with (_shot) instance_destroy();
    }
    break;
}
