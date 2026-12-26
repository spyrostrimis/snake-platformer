/// A snowball cannon. A snake climbs on with Tongue. On it, Left / Right turn the barrel and
/// Up / Down raise and lower it; holding Tongue fills the meter through three levels, letting go
/// fires (as with THE SLINGSHOT). Roll or Boost: climbs off. A hit throws the snake off, too.
image_speed = 0;
gunner = noone;
aim = 60;                   // degrees: 0 to the right, 90 straight up, 180 to the left
charge = 0;                 // steps Tongue has been held
armed = false;              // Tongue was let go since it climbed on (or last fired)
wait = 0;                   // steps until the next snowball is in (see CANNON_WAIT)
kick = 0;                   // the barrel's recoil

/// The speed of a shot charged _c steps.
shot_speed = function(_c) { return 9 + 7 * clamp(_c / CANNON_FULL, 0, 1); };
muzzle = function() { return [x + lengthdir_x(72, aim), y - 40 + lengthdir_y(72, aim)]; };

leave = function(_p)
{
    gunner = noone;
    charge = 0;
    _p.xmas_seat = noone;
    _p.sprung = true;
};

/// Snake _p climbs on.
mount = function(_p)
{
    var _g = obj_game;
    gunner = _p;
    _p.xmas_seat = id;
    _p.ball = false;
    _p.boost_t = 0;
    _p.tongue_t = 0;
    _p.tongue_len = 0;
    armed = false;
    charge = 0;
    if (instance_exists(obj_xmas_bigtree)) aim = (x < obj_xmas_bigtree.x) ? 60 : 120;
    _g.play_sfx(_g.sfx.flag);
    var _ks = xmas_keys(_p);
    _g.clear_messages();
    _g.say("HOLD " + act_text(_ks, "tongue") + ", LET GO: FIRE!   " + act_text(_ks, "roll") + ": CLIMB OFF", 200, _p.stats);
};

/// One step of snake _p on it (see xmas_snake_step). False when it isn't on it any more.
ride = function(_p, _in)
{
    var _g = obj_game;
    // Hit (or sent back to its checkpoint): off it goes.
    if (gunner != _p || _p.invuln > 100 || point_distance(_p.x, _p.y, x, y) > 130) { leave(_p); return false; }
    if (_in.roll_held || _in.boost) { leave(_p); _p.vy = -7; _g.play_sfx(_g.sfx.jump); return true; }
    var _turn = 1.5;
    if (_in.left) aim += _turn;
    if (_in.right) aim -= _turn;
    if (_in.jump_held) aim = approach(aim, 90, _turn);
    if (_in.down) aim += (aim > 90) ? _turn : -_turn;
    aim = clamp(aim, 12, 168);
    var _side = (aim > 90) ? -1 : 1;
    if (wait > 0) wait--;
    kick *= 0.85;
    if (_p.parry_t > 0) { charge = 0; armed = false; }
    else if (!_in.tongue_held)
    {
        if (charge > 0 && armed) fire(_p);
        charge = 0;
        armed = true;
    }
    else if (armed && wait == 0) charge = min(charge + 1, CANNON_FULL);
    _p.facing = _side;
    _p.x = lerp(_p.x, x - _side * 30, 0.4);
    _p.y = lerp(_p.y, y - 48, 0.4);
    _p.vx = 0;
    _p.vy = 0;
    _p.on_ground = true;
    with (_p) update_body();
    return true;
};

fire = function(_p)
{
    var _g = obj_game;
    var _m = muzzle(), _sp = shot_speed(charge);
    var _vx = lengthdir_x(_sp, aim), _vy = lengthdir_y(_sp, aim);
    // (Online, the host makes the snowball.)
    if (xmas_net_joiner()) _g.net_event({ t: "xfire", i: net_id, x: _m[0], y: _m[1], vx: _vx, vy: _vy });
    else xmas_make(_m[0], _m[1], obj_xmas_shot, { vx: _vx, vy: _vy, by: _p });
    wait = CANNON_WAIT;
    kick = 12;
    armed = false;
    if (xmas_net_joiner()) xmas_sfx("cannon"); else xmas_world_sfx(_g.xmas.sfx.cannon);
    part_particles_create(_g.ps, _m[0], _m[1], _g.pt_dust, 10);
    _g.burst(_m[0], _m[1], c_white, 8);
};
