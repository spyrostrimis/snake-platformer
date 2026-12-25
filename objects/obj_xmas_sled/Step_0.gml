var _g = obj_game;
if (_g.state != "play" || !_g.xmas.playing || !instance_exists(obj_xmas_slide)) exit;
var _hill = obj_xmas_slide;
if (hint_t > 0) hint_t--;
for (var _k = 0; _k < 2; _k++) if (hop_t[_k] > 0) hop_t[_k]--;

if (state == "wait")
{
    // Every snake that's still up here has to be on it. (One that is out of lives can't come.)
    var _need = 0;
    with (obj_player) if (x < other.home_x + 200) _need++;
    var _on = seated();
    if (xmas_net_joiner() ? net_go : (_on > 0 && _on >= _need))
    {
        // Everybody's on: it tips over the edge, and this time it goes.
        tip_t = 0;
        if (go_t == 0) { _g.play_sfx(_g.sfx.charge); xmas_sfx("jingle"); xmas_clear(); xmas_say("HOLD ON TO YOUR HATS!", 90); }
        go_t++;
        angle = lerp(0, -26, min(1, sqr(go_t / 40)));
        x = home_x + 26 * min(1, sqr(go_t / 40));
        if (go_t >= 40) { state = "go"; vx = 2.5; vy = 0; air = false; xmas_sfx("whizz"); }
        exit;
    }
    go_t = 0;
    if (_on == 0) { tip_t = 0; rest_t = 0; }
    else if (tip_t == 0 && _on < 2 && --rest_t <= 0) { tip_t = 1; _g.play_sfx(_g.sfx.charge); }
    if (tip_t > 0)
    {
        // Only one: over it goes... almost... and back up.
        tip_t++;
        var _k = tip_t / 110;
        var _lean = (_k < 0.45) ? sin(_k / 0.45 * pi / 2) : ((_k < 0.62) ? 1 + sin((_k - 0.45) * 90) * 0.05 : max(0, cos((_k - 0.62) / 0.38 * pi / 2)));
        angle = -24 * _lean;
        x = home_x + 22 * _lean;
        if (tip_t == 50)
        {
            _g.play_sfx(_g.sfx.rebound);
            for (var _i = 0; _i < 2; _i++) if (riders[_i] != noone) { riders[_i].talk = choose("TOO LIGHT!", "IT NEEDS MORE SNAKE!", "COME ON, JUMP ON!"); riders[_i].talk_t = 110; }
            with (obj_player) if (xmas_seat_of(id) == noone) xmas_say("THE SLEIGH IS TOO LIGHT: JUMP ON TOO!", 130, stats);
        }
        if (tip_t >= 110)
        {
            tip_t = 0;
            rest_t = 130;
            _g.play_sfx(_g.sfx.bonk);
            part_particles_create(_g.ps, home_x - 40, home_y, _g.pt_dust, 6);
        }
    }
    else
    {
        angle = approach(angle, 0, 1);
        x = approach(x, home_x, 2);
    }
    exit;
}
if (state == "done") exit;

// ---------- Down the slide ----------
go_t++;
var _s = _hill.steep(x);
if (!air) vx += _s * 0.24 + 0.015;
vx = clamp(vx, 0, 12.5);
var _flat = x > _hill.x2 - 220;
if (_flat && !air) vx = max(0, vx - 0.42);
x += vx;
var _y = _hill.surface(x);
if (air)
{
    vy += 0.4;
    y += vy;
    angle = lerp(angle, -darctan(vy / max(vx, 1)) * 0.5, 0.12);
    if (y >= _y)
    {
        // Down again, in a cloud of snow.
        y = _y;
        air = false;
        vy = 0;
        _g.shake(6);
        _g.play_sfx(_g.sfx.bonk);
        part_particles_create(_g.ps, x, y, _g.pt_dust, 16);
        _g.burst(x, y - 6, c_white, 14);
    }
}
else
{
    var _rise = _y - y;
    if (_rise > vy + 1.1 && !_flat)
    {
        // Off the lip of a bump: it flies.
        air = true;
        y += vy;
        vy = min(vy, 0) * 1.5 - 1.5;
        xmas_sfx("whizz");
        for (var _i = 0; _i < 2; _i++) if (riders[_i] != noone) { riders[_i].talk = choose("WHEEE!", "WAAAAH!", "SNOW WAY!", "MY HAT!"); riders[_i].talk_t = 60; }
    }
    else
    {
        vy = _rise;
        y = _y;
        angle = lerp(angle, -darctan(_s), 0.35);
        // Snow sprays from under the runners.
        if (vx > 2 && _g.frame mod 2 == 0) { part_particles_create(_g.ps, x - 50, y - 2, _g.pt_dust, 2); part_particles_create_colour(_g.ps, x - 40, y - 4, _g.pt_spark, c_white, 1); }
    }
}
if (_flat && vx <= 0.4 && !air)
{
    // Off they go, head first into the snow: from here on they come back to this spot.
    state = "done";
    y = _y;
    angle = 0;
    _g.shake(8);
    _g.play_sfx(_g.sfx.boss_hit);
    part_particles_create(_g.ps, x + 40, y, _g.pt_dust, 20);
    for (var _i = 0; _i < 2; _i++) if (riders[_i] != noone)
    {
        var _p = riders[_i];
        leave(_p, 3.2 - _i * 1.2, -8);
        _p.stats.checkpoint_x = x + 90 - _i * 26;
        _p.stats.checkpoint_y = y - 13;
    }
    xmas_say("THAT WAS SNOW MUCH FUN! NOW FIND THE LETTERS!", 150);
}
