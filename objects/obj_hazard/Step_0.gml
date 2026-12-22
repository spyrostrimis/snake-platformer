/// Fly, break on the ground or walls, and hurt the snake on contact (a rolling ball smashes it).
/// Boulders roll along the floor instead; venom leaves a poison puddle where it lands.
var _g = obj_game;
if (_g.state != "play") exit;
if (net_mirror())
{
    // Online, the joiner's projectiles copy the host's, and only hit the joiner's snake.
    x = lerp(x, net_tx, 0.5);
    y = lerp(y, net_ty, 0.5);
    var _me = (array_length(_g.pl) == 2) ? _g.pl[_g.my_pid].inst : noone;
    // (The monkey's big honey is for the boss only: it passes snakes by.)
    if (sprite_index != spr_honeybig && instance_exists(_me) && !_me.hidden && touches(_me))
    {
        // (A parry here can't turn the host's projectile round: the tail shield just stops it.)
        if (!lasts() && _me.parry_covers(x, y)) _me.parry_block(x, y);
        else if (lasts())
        {
            // A boulder or puddle stays; only a boosting snake smashes a boulder.
            if (!lasting_hit(_me)) exit;
        }
        else if (sprite_index == spr_honey) with (_me) honey_stick();
        else if (swatted_by(_me)) _g.burst(x, y, c_white, 6);
        else with (_me) take_hit(sign(x - other.x), noone, other.from_boss());
        if (sprite_index == spr_ink && !_me.ball && !_me.parry_safe()) _me.inked = 170;
        _g.net_gone[$ string(net_id)] = true;
        _g.net_event({ t: "hazard", i: net_id });
        instance_destroy();
    }
    exit;
}

// ---------- A whirlwind of wasps: spins along the sand, back and forth ----------
if (whirl)
{
    x += vx;
    life--;
    if (is_blocking(tile_at(x + sign(vx) * 24, y)) || (vx < 0 && x < wx1) || (vx > 0 && x > wx2)) vx = -vx;
    if (_g.frame mod 5 == 0) part_particles_create(_g.ps, x + random_range(-16, 16), y + 46, _g.pt_dust, 1);
    if (life <= 0)
    {
        _g.burst(x, y + 20, make_colour_rgb(255, 220, 60), 8);
        instance_destroy();
        exit;
    }
    with (obj_player) if (!remote && !hidden && other.touches(id)) other.lasting_hit(id);
    exit;
}

// ---------- A boulder: rolls left along the floor until it drops off a cliff ----------
if (roll)
{
    var _vx = vx;
    vy = min(vy + 0.45, 10);
    entity_move();
    image_angle -= _vx * 3.2;
    if (hit_wall != 0)
    {
        // Ran into a wall: it bursts into gravel.
        part_particles_create(_g.ps, x, y, _g.pt_rock, 12);
        instance_destroy();
        exit;
    }
    vx = _vx;
    if (on_ground && _g.frame mod 6 == 0) part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 1);
    if (y > _g.lvl_h * TILE + 48 || x < -48 || x > _g.lvl_w * TILE + 48) { instance_destroy(); exit; }
    // Parried, it rolls back flattening the creatures in its way.
    if (reflected) { reflect_sweep(); exit; }
    var _gone = false;
    with (obj_player) if (!_gone && !remote && !hidden && other.touches(id)) _gone = other.lasting_hit(id);
    if (_gone) instance_destroy();
    exit;
}

// ---------- A banknote boomerang: out, slowing, and back again ----------
if (boomer != 0)
{
    t += 1;
    vx -= boomer * 0.13;
    x += vx;
    y += vy + sin(t * 0.1) * 1.3;
    image_angle += 15;
    life--;
    if (life <= 0 || (t > 40 && sign(vx) == -boomer && abs(x - home_x) < 20) || x < -40 || x > _g.lvl_w * TILE + 40)
    {
        _g.burst(x, y, make_colour_rgb(150, 220, 140), 4);
        instance_destroy();
        exit;
    }
    var _hb = noone;
    with (obj_player) if (!remote && !hidden && _hb == noone && other.touches(id)) _hb = id;
    if (_hb != noone && parry_reflect(_hb)) exit;
    if (_hb != noone)
    {
        if (_hb.ball) _g.burst(x, y, c_white, 6);
        else with (_hb) take_hit(sign(x - other.x), noone, other.from_boss());
        instance_destroy();
    }
    exit;
}

// ---------- The monkey's big honey: thrown at the boss, it sticks to it ----------
if (sprite_index == spr_honeybig)
{
    vy += grav;
    x += vx;
    y += vy;
    image_angle += vx * 4;
    life--;
    var _done = life <= 0 || y > _g.lvl_h * TILE;
    with (obj_boss_golem) if (!_done && abs(x - other.x) < hw + 14 && abs(y - other.y) < hh + 14) { honey_stick(); _done = true; }
    if (!_done && is_blocking(tile_at(x, y + 6))) { _g.burst(x, y, make_colour_rgb(255, 190, 40), 8); _done = true; }
    if (_done) instance_destroy();
    exit;
}

t += 0.1;
if (curve != 0)
{
    var _cs = point_distance(0, 0, vx, vy);
    var _cd = point_direction(0, 0, vx, vy) + curve;
    vx = lengthdir_x(_cs, _cd);
    vy = lengthdir_y(_cs, _cd);
}
vy += grav;
x += vx + (sway ? sin(t) * 1.2 : 0);
y += vy;
image_angle += sway ? sin(t) * 3 : (spin ? vx * 5 : 0);
life--;
// Parried, it hits creatures and bosses instead of snakes (before the ground can stop it, so
// one coming down at a boss's feet still counts).
if (reflected && reflect_strike()) exit;

var _t = tile_at(x, y + 6);
var _still = sprite_index == spr_puddle;     // a puddle lies on the floor: only time ends it
// Venom coming down splashes on a plank too (and leaves its puddle there).
var _on_log = sprite_index == spr_venom && vy > 0 && _t == T_ONEWAY && (y + 6) - floor((y + 6) / TILE) * TILE < 10;
if (life <= 0 || (!_still && (is_blocking(_t) || _on_log || y > _g.lvl_h * TILE)))
{
    part_particles_create(_g.ps, x, y, _g.pt_dust, 3);
    // A missile coming down blows up on the ground.
    if (sprite_index == spr_missile && vy > 0 && life > 0)
    {
        _g.burst(x, y, make_colour_rgb(255, 150, 40), 14);
        _g.burst(x, y - 8, make_colour_rgb(255, 230, 120), 8);
        _g.shake(4);
        _g.play_sfx(_g.sfx.smash);
    }
    // Lava and fire splash where they land.
    if (sprite_index == spr_pollen) _g.burst(x, y, make_colour_rgb(255, 210, 90), 3);
    if ((sprite_index == spr_lavadrop || sprite_index == spr_fireball) && life > 0) _g.burst(x, y, make_colour_rgb(255, 140, 40), 6);
    // A bomb blows up where it lands, and the blast hurts a snake close by.
    if (sprite_index == spr_bomb && life > 0)
    {
        _g.burst(x, y, make_colour_rgb(255, 150, 40), 16);
        _g.burst(x, y - 8, make_colour_rgb(90, 90, 90), 10);
        _g.shake(5);
        _g.play_sfx(_g.sfx.smash);
        var _bx = x;
        var _by = y;
        var _bs = from_boss();
        if (!reflected) with (obj_player) if (!remote && !hidden && point_distance(x, y, _bx, _by) < 46) take_hit(sign(x - _bx), [_bx, _by], _bs);
    }
    // Venom splashes into a poison puddle on the floor.
    if (sprite_index == spr_venom && life > 0 && (is_blocking(_t) || _on_log))
    {
        var _floor = floor((y + 6) / TILE) * TILE;
        // The floor top: climb out of the block it landed in.
        while (is_blocking(tile_at(x, _floor - 1)) && _floor > 0) _floor -= TILE;
        var _p = instance_create_layer(x, _floor - 4, "Instances", obj_hazard);
        _p.sprite_index = spr_puddle;
        _p.spin = false;
        _p.image_angle = 0;
        _p.life = 220;
        _p.boss_shot = boss_shot;
        _p.net_id = _g.net_next_id++;
    }
    instance_destroy();
    exit;
}
if (reflected) exit;
// The first snake it touches.
var _hit = noone;
with (obj_player) if (!remote && !hidden && _hit == noone && other.touches(id)) _hit = id;
if (_hit != noone && !lasts() && parry_reflect(_hit)) exit;
if (_hit != noone)
{
    if (lasts()) lasting_hit(_hit);
    else if (sprite_index == spr_honey) { with (_hit) honey_stick(); _g.burst(x, y, make_colour_rgb(255, 190, 40), 6); instance_destroy(); }
    else
    {
        if (swatted_by(_hit)) _g.burst(x, y, c_white, 6);
        else with (_hit) take_hit(sign(x - other.x), other.id, other.from_boss());
        // Octopus ink blots the snake's screen for a while.
        if (sprite_index == spr_ink && !_hit.ball && !_hit.parry_safe()) _hit.inked = 170;
        if (sprite_index == spr_ink) _g.burst(x, y, make_colour_rgb(40, 20, 60), 14);
        instance_destroy();
    }
}
