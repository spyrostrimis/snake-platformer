/// The sleigh at the top of the snow slide. It only goes with every snake on it: with one, it
/// tips over the edge... and back up again. The snakes jump on (and off, with Jump) while it
/// waits; at the bottom it throws them off into the snow, where the level begins.
depth = layer_get_depth(layer_get_id("Instances")) + 5;        // (its front is drawn by obj_xmas_ctrl, over the snakes)
state = "wait";         // wait | go | done
riders = [noone, noone];    // who sits where: front, back
home_x = x;
home_y = y;
angle = 0;
vx = 0;
vy = 0;
air = false;
tip_t = 0;              // steps into the tip with one snake (0: not tipping)
rest_t = 0;             // steps until it tips again
go_t = 0;
hint_t = 0;
net_go = false;          // online, joiner: the host's sleigh is off
hop_t = [0, 0];          // per snake: steps until it can get on again after hopping off

/// How many snakes sit in it.
seated = function() { return (riders[0] != noone) + (riders[1] != noone); };

/// Puts snake _p down where its seat is now.
place = function(_p, _seat)
{
    var _sx = (_seat == 0) ? 26 : -24, _sy = -50;
    _p.x = x + lengthdir_x(_sx, angle) + lengthdir_x(_sy, angle - 90);
    _p.y = y + lengthdir_y(_sx, angle) + lengthdir_y(_sy, angle - 90);
    _p.vx = 0;
    _p.vy = 0;
    // (Its body lies curled up in the sleigh.)
    for (var _i = 0; _i < array_length(_p.segs); _i++) _p.segs[_i] = [_p.x - 8 - (_i mod 3) * 5, _p.y + 9 + (_i mod 2) * 3];
};

/// Snake _p hops off.
leave = function(_p, _vx, _vy)
{
    for (var _k = 0; _k < 2; _k++) if (riders[_k] == _p) riders[_k] = noone;
    _p.xmas_seat = noone;
    _p.vx = _vx;
    _p.vy = _vy;
    _p.sprung = true;
    with (_p) reset_body();
};

/// One step of snake _p on it (see xmas_snake_step). False when it isn't on it any more.
ride = function(_p, _in)
{
    var _seat = (riders[0] == _p) ? 0 : 1;
    if (riders[_seat] != _p) { _p.xmas_seat = noone; return false; }
    _p.facing = 1;
    if (state == "wait" && go_t == 0 && _in.jump_pressed)
    {
        leave(_p, -5, -8);
        hop_t[_p.pid] = 45;
        obj_game.play_sfx(obj_game.sfx.jump);
        return true;
    }
    // They pick up what they ride through, in turns (so one doesn't get all of it).
    var _alone = seated() < 2;
    with (obj_pickup) if ((_alone || abs(net_id) mod 2 == _seat) && !grabbed && can_take() && abs(x - _p.x) < 34 && abs(y - _p.y) < 44) collect_now(_p);
    return true;
};

/// Lets the snakes on, and keeps the others from walking past it. (Called by obj_xmas_ctrl
/// after the snakes' own moves, like the rest of the ride.)
board = function()
{
    if (state == "wait") with (obj_player)
    {
        if (remote || xmas_seat_of(id) != noone || x > other.home_x + 200) continue;
        var _feet = y + hh, _by = other.home_y;
        if (x < other.home_x - 78) continue;
        if (other.hop_t[pid] > 0 && _feet <= _by - 24)
        {
            // Just hopped off: clear of it, to its left.
            vx = min(vx, -5);
            continue;
        }
        if (_feet > _by - 24)
        {
            // Beside it: jump!
            x = other.home_x - 78;
            vx = min(vx, 0);
            if (other.hint_t == 0 && on_ground) { other.hint_t = 100; talk = "JUMP ON!"; talk_t = 70; }
            continue;
        }
        x = min(x, other.home_x + 60);
        if (vy < 0 || _feet < _by - 64 || snug != "" || sling != "") continue;
        // Aboard: the front seat first.
        var _k = (other.riders[0] == noone) ? 0 : 1;
        if (other.riders[_k] != noone) continue;
        other.riders[_k] = id;
        xmas_seat = other.id;
        ball = false;
        boost_t = 0;
        tongue_t = 0;
        tongue_len = 0;
        copter = false;
        parry_t = 0;
        obj_game.play_sfx(obj_game.sfx.bonk);
        part_particles_create(obj_game.ps, x, _by, obj_game.pt_dust, 6);
        other.rest_t = 6;
    }
    for (var _k = 0; _k < 2; _k++) if (riders[_k] != noone)
    {
        if (!instance_exists(riders[_k])) riders[_k] = noone;
        else place(riders[_k], _k);
    }
};

/// Online, joiner: how far the host's sleigh is (_phase: 0 waiting, 1 on its way, 2 done) and who
/// sits where there (_r: their pid, or -1). _me and _mate are the snakes here (or noone).
net_riders = function(_phase, _r, _me, _mate)
{
    if (state != "wait" || go_t > 0 || net_go) return;
    var _mine = (_me != noone && xmas_seat_of(_me) == id);
    if (_phase == 2 && !_mine)
    {
        // It went without this snake (it was out): it's down there already.
        state = "done";
        angle = 0;
        with (obj_xmas_slide) { other.x = x2 - 60; other.y = surface(x2 - 60); }
        return;
    }
    var _new = [noone, noone];
    for (var _k = 0; _k < 2; _k++)
    {
        if (_r[_k] == 1 - obj_game.my_pid) _new[_k] = _mate;
        else if (_r[_k] == obj_game.my_pid && (_mine || _phase == 1)) _new[_k] = _me;
    }
    // (Just aboard, and the host doesn't know yet.)
    if (_mine && !array_contains(_new, _me)) { if (_new[0] == noone) _new[0] = _me; else if (_new[1] == noone) _new[1] = _me; }
    if (_mate != noone && xmas_seat_of(_mate) == id && !array_contains(_new, _mate)) _mate.xmas_seat = noone;
    riders = _new;
    for (var _k = 0; _k < 2; _k++) if (riders[_k] != noone) riders[_k].xmas_seat = id;
    if (_phase >= 1) net_go = true;
};

/// The part in front of the snakes.
draw_front = function() { draw_sprite_ext(sprite_index, 1, x, y, 1, 1, angle, c_white, 1); };
