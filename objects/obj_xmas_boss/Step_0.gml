// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); if (quote_t > 0) quote_t--; exit; }
event_inherited();
image_speed = 0;
var _g = obj_game;
if (_g.state != "play") exit;
if (quote_t > 0) quote_t--;
if (!active)
{
    state = "hop";
    fit();
    image_index = (_g.frame div 40) mod 2;
    vx = 0;
    vy = min(vy + gravity_pull, 9);
    entity_move();
    exit;
}

// Everybody left (fell off the clouds, or lost a life): he goes back to sleep, keeping his damage.
alone_t = (in_arena_snake() == noone) ? alone_t + 1 : 0;
if (alone_t > 200)
{
    alone_t = 0;
    active = false;
    timer = 90;
    _g.play_music(_g.lvl.music);
    exit;
}

var _angry = hp <= hp_max / 2;
var _p = instance_nearest(x, y, obj_player);
timer--;

// A hit: he melts a little.
if (hp < last_hp)
{
    last_hp = hp;
    size = lerp(0.62, 1, hp / hp_max);
    fit();
    part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 10);
    speak(["HEY! I'M MELTING!", "MY BOTTOM BALL!", "THAT WAS COLD!", "NOT THE SCARF!", "BRRR-UTAL!"]);
    if (state == "dizzy") timer = min(timer, 40);
}

switch (state)
{
    case "hop":
        image_index = on_ground ? ((timer mod 26 < 8) ? 2 : (_g.frame div 20) mod 2) : 3;
        if (!on_ground) break;
        vx = 0;
        if (_p != noone) facing = (_p.x > x) ? 1 : -1;
        if (timer <= 0)
        {
            turn = (turn + 1) mod 3;
            if (turn == 0) { state = "throw"; timer = 30; shots = _angry ? 5 : 3; speak(["SNOWBALL FIGHT!", "CATCH!", "HAVE AN ICE DAY!"]); }
            else if (turn == 1) { state = "nose"; timer = 46; shots = _angry ? 2 : 1; speak(["I SMELL SNAKES!", "NOSE ONE BETTER!", "EAT YOUR VEGETABLES!"]); }
            else { state = "roll"; timer = 30; bounces = 0; fit(); speak(["LET'S ROLL!", "SNOW WAY OUT!"]); }
            xmas_world_sfx(_g.sfx.charge);
        }
        else if (timer mod 26 == 0)
        {
            vy = -(6.5 + random(2));
            vx = facing * (_angry ? 3.4 : 2.5);
        }
        break;

    case "throw":
        vx = 0;
        if (_p != noone) facing = (_p.x > x) ? 1 : -1;
        image_index = (timer > 12) ? 1 : 4;
        if (timer <= 0)
        {
            var _sx = x + facing * 50 * size, _sy = y - 40 * size, _time = 48, _grav = 0.3;
            var _tx = (_p != noone) ? _p.x + _p.vx * 14 : x + facing * 200, _ty = (_p != noone) ? _p.y : y + hh;
            shoot(spr_xmas_snowball, _sx, _sy, (_tx - _sx) / _time, (_ty - _sy - 0.5 * _grav * _time * _time) / _time, _grav);
            xmas_world_sfx(_g.sfx.throw_);
            timer = 20;
            if (--shots <= 0) { state = "hop"; timer = _angry ? 60 : 100; }
        }
        break;

    case "nose":
        // He takes aim (his nose grows), then fires it straight at the snake.
        vx = 0;
        if (_p != noone && timer > 12) facing = (_p.x > x) ? 1 : -1;
        image_index = (timer > 0) ? 5 : 4;
        if (timer == 0)
        {
            var _nx = x + facing * 46 * size, _ny = y - 28 * size;
            var _dir = (_p != noone) ? point_direction(_nx, _ny, _p.x, _p.y) : ((facing > 0) ? 0 : 180);
            var _sp = _angry ? 6.6 : 5.4;
            var _c = shoot(spr_xmas_carrot, _nx, _ny, lengthdir_x(_sp, _dir), lengthdir_y(_sp, _dir), 0);
            _c.spin = false;
            _c.image_angle = _dir;
            xmas_world_sfx(_g.sfx.pop);
        }
        if (timer <= -26)
        {
            if (--shots > 0) timer = 34;
            else { state = "hop"; timer = _angry ? 60 : 100; }
        }
        break;

    case "roll":
        image_index = 7;
        if (timer > 0) { vx = 0; roll_a += facing * -14; break; }     // (winding up on the spot)
        vx = facing * (_angry ? 8 : 6.4);
        roll_a -= vx * 1.6;
        if (_g.frame mod 4 == 0) part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 2);
        if ((facing < 0 && x <= arena_x1 + 4) || (facing > 0 && x >= arena_x2 - 4) || hit_wall != 0)
        {
            facing = -facing;
            _g.shake(8);
            xmas_world_sfx(_g.sfx.bonk);
            if (++bounces >= 2)
            {
                state = "dizzy";
                timer = 170;
                vx = 0;
                roll_a = 0;
                fit();
                speak(["WHICH WAY IS UP?", "WHO SPUN THE SKY?", "SO... MANY... SNAKES..."]);
                // Angry, the crash brings the icicles down.
                if (_angry) for (var _k = 0; _k < 6; _k++) { var _i = shoot(spr_xmas_icicle, arena_x1 + 20 + (arena_x2 - arena_x1 - 40) * (_k + random(0.8)) / 6, 6 - irandom(60), 0, 0.5, 0.1); _i.spin = false; _i.image_angle = 0; }
            }
        }
        break;

    case "dizzy":
        image_index = 6;
        vx = 0;
        if (timer <= 0) { state = "hop"; timer = _angry ? 60 : 90; }
        break;
}
var _fell = !on_ground && vy > 5;
vy = min(vy + gravity_pull, 9);
entity_move();
x = clamp(x, arena_x1, arena_x2);
if (_fell && on_ground) { _g.shake(5); xmas_world_sfx(_g.sfx.bonk); part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 8); }
