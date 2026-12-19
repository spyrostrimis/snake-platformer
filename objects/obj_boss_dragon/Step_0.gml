var _g = obj_game;
if (!ready)
{
    // His canyon floor, and how high he flies over it (worked out the same on both PCs).
    ready = true;
    var _ty = floor(y / TILE);
    while (_ty < _g.lvl_h && !is_blocking(grid_type(floor(x / TILE), _ty))) _ty++;
    ground_y = _ty * TILE;
    hover_y = ground_y - 172;
    y = hover_y;
    cam_lock_y = max(0, ground_y + 30 - 360);
}
// His tail club, down after a slam, strikes and can be stomped or boosted: this PC's snakes.
if (floor(image_index) == 3) f3_t++; else f3_t = 0;
if (_g.state == "play" && f3_t > 0)
{
    var _tp = tail_point();
    var _me = id;
    with (obj_player)
    {
        if (remote || hidden || abs(x - _tp[0]) > hw + 26 || abs(y - _tp[1]) > hh + 26) continue;
        // A boost into the club where it lies. (His box doesn't reach the ground while he hangs
        // low over it, so a dash along the ground would slip under him without this.) Like a
        // boost into any boss: it hits, and the ball bounces off.
        if (boost_t > 0) { boost_into_boss(_me); continue; }
        // (Like any stomp on a boss: not in his safe time, and one bounce at a time. The club
        // strikes as it lands, a special move, but not a snake bouncing clear of him.)
        var _passing = boss_safe == _me && boss_pass_t > 0;
        if (boost_t == 0 && (vy > 1.5 || (copter && vy > 0)) && y < _tp[1] - 8 && _me.hurt_t == 0 && !_passing)
        {
            with (_me) { stomp_blow = true; kill(1, other.id); if (instance_exists(id)) stomp_blow = false; }
            stomp_bounce(9, _me);
        }
        else if (_me.f3_t < 10 && invuln == 0 && !(boss_safe == _me && boss_safe_t > 0)) take_hit(sign(x - _tp[0]), noone, true);
    }
}
// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); exit; }
event_inherited();
if (_g.state != "play") exit;
if (!active) { image_index = (_g.frame div 14) mod 2; y = hover_y + sin(_g.frame * 0.04) * 8; exit; }
var _angry = hp <= hp_max / 2;
timer--;
t += 0.02;
var _p = instance_nearest(x, y, obj_player);

// Every hit: he roars and rises (the tail comes up).
if (hp < last_hp)
{
    last_hp = hp;
    _g.play_sfx(_g.sfx.growl);
    state = "recoil";
    timer = 30;
}

switch (state)
{
    case "fly":
        // Circling over the canyon above the snakes.
        image_index = (_g.frame div 8) mod 2;
        if (_p != noone)
        {
            facing = (_p.x >= x) ? 1 : -1;
            x = approach(x, clamp(_p.x + sin(t * 3) * 180, arena_x1 + 60, arena_x2 - 60), _angry ? 2.8 : 2.2);
        }
        y = approach(y, hover_y + sin(t * 6) * 18, 2);
        if (timer <= 0 && _p != noone)
        {
            var _r = irandom(99);
            if (_r < 26) { state = "rain"; timer = 130; facing = (x < (arena_x1 + arena_x2) / 2) ? 1 : -1; }
            else if (_r < 50) { state = "swoop"; timer = 40; }
            else if (_r < 74) { state = "ring"; timer = 34; _g.play_sfx(_g.sfx.charge); }
            else { state = "tail_go"; timer = 70; facing = (x >= _p.x) ? 1 : -1; tail_go_x = clamp(_p.x + facing * 132, arena_x1, arena_x2); }
        }
        break;

    case "rain":
        // Across the canyon, fireballs dropping straight down.
        image_index = (_g.frame div 6) mod 2;
        x += facing * (_angry ? 3.6 : 3);
        y = approach(y, hover_y - 20, 2);
        if (timer mod (_angry ? 10 : 14) == 0) fire(x, y + 34, 0, 2, 0.18);
        if (timer <= 0 || (facing > 0 && x >= arena_x2 - 20) || (facing < 0 && x <= arena_x1 + 20)) { state = "fly"; timer = _angry ? 50 : 70; }
        break;

    case "swoop":
        // Down low, facing a snake...
        image_index = (_g.frame div 6) mod 2;
        if (_p != noone) facing = (_p.x >= x) ? 1 : -1;
        y = approach(y, ground_y - 120, 4);
        if (timer <= 0) { state = "breath"; timer = 0; shots = _angry ? 12 : 9; _g.play_sfx(_g.sfx.hiss); }
        break;

    case "breath":
        // ...and a stream of fire across at it.
        image_index = 2;
        if (timer <= 0)
        {
            var _mx = x + facing * 130, _my = y - 40;
            var _a = (_p != noone) ? point_direction(_mx, _my, _p.x, _p.y) : (facing > 0 ? 330 : 210);
            _a += random_range(-6, 6);
            fire(_mx, _my, lengthdir_x(6.4, _a), lengthdir_y(6.4, _a), 0);
            shots--;
            timer = 5;
            if (shots <= 0) { state = "rise"; timer = 0; }
        }
        break;

    case "ring":
        // Charging up... and rings of fire bursting out.
        image_index = 2;
        x += irandom_range(-1, 1);
        if (timer == 0 || (_angry && timer == -18))
        {
            var _n = _angry ? 14 : 11;
            var _off = random(360);
            for (var _k = 0; _k < _n; _k++) fire(x, y, lengthdir_x(3.2, _off + _k * 360 / _n), lengthdir_y(3.2, _off + _k * 360 / _n), 0);
            _g.play_sfx(_g.sfx.smash);
            _g.shake(6);
        }
        if (timer <= (_angry ? -30 : -10)) { state = "fly"; timer = _angry ? 50 : 75; }
        break;

    case "tail_go":
        // His back to the snake: he drops low, the tail club over it...
        image_index = (_g.frame div 6) mod 2;
        x = approach(x, tail_go_x, 5);
        y = approach(y, ground_y - 104, 4);
        if ((abs(x - tail_go_x) < 6 && abs(y - (ground_y - 104)) < 6) || timer <= 0)
        {
            // ...and slams it down. It lies there a moment: hit it now!
            state = "tail";
            timer = _angry ? 80 : 100;
            _g.shake(14);
            _g.play_sfx(_g.sfx.smash);
            var _tp = tail_point();
            part_particles_create(_g.ps, x - facing * 132, ground_y, _g.pt_rock, 14);
        }
        break;

    case "tail":
        image_index = 3;
        if (timer <= 0) { state = "rise"; timer = 0; }
        break;

    case "recoil":
        image_index = 4;
        y = approach(y, hover_y, 3);
        if (timer <= 0) { state = "fly"; timer = 40; }
        break;

    case "rise":
        image_index = (_g.frame div 6) mod 2;
        y = approach(y, hover_y, 3);
        if (abs(y - hover_y) < 4) { state = "fly"; timer = _angry ? 45 : 65; }
        break;
}
