// Online, the joiner's creatures copy the host's instead of thinking.
if (net_mirror()) { mirror_step(); if (quote_t > 0) quote_t--; exit; }
event_inherited();
image_speed = 0;
var _g = obj_game;
if (_g.state != "play") exit;
if (quote_t > 0) quote_t--;
if (asleep) { vx = 0; y = foot_y - hh; exit; }
if (!active)
{
    // Awake, waiting for them.
    image_index = (_g.frame div 40) mod 2;
    state = "stalk";
    timer = 50;
    vx = 0;
    vy = min(vy + gravity_pull, 10);
    entity_move();
    var _q = instance_nearest(x, y, obj_player);
    if (_q != noone) facing = (_q.x > x) ? 1 : -1;
    exit;
}

// Nobody left in his arena: he waits, keeping his damage.
alone_t = (in_arena_snake() == noone) ? alone_t + 1 : 0;
if (alone_t > 200)
{
    alone_t = 0;
    active = false;
    _g.play_music(_g.lvl.music);
    exit;
}

// A hit: he backs off (stuck, he takes two before he gets loose), and each third of his health
// lost makes him angrier: a howl first.
if (hp < last_hp)
{
    last_hp = hp;
    speak(["IS THAT ALL?!", "MY BEAUTIFUL FUR!", "YOU'LL PAY FOR THAT!", "I'LL PUT YOU ON THE MENU!"]);
    var _new = (hp > hp_max * 2 / 3) ? 1 : ((hp > hp_max / 3) ? 2 : 3);
    if (state == "stuck") { if (++hits_down >= 2) timer = min(timer, 12); }
    else if (state == "stalk" || state == "slam") { state = "stalk"; timer = min(timer, 14); }
    if (_new > phase)
    {
        phase = _new;
        begin_attack("howl");
        last_attack = "howl";
        quote = (phase == 2) ? "NOW I'M ANGRY!" : "NO MORE MISTER NICE DEER!";
        safe_for(90);
    }
}

var _p = target();
timer--;
var _grav = true;
var _was_air = !on_ground;

switch (state)
{
    case "stalk":
        // Comes closer, looking for an opening.
        image_index = 2 + (_g.frame div (11 - phase * 2)) mod 2;
        if (_p != noone)
        {
            if (abs(_p.x - x) > 24) facing = (_p.x > x) ? 1 : -1;
            vx = facing * (1.1 + phase * 0.5);
        }
        if (timer <= 0 && on_ground) choose_attack();
        break;

    case "aim":
        // Paws the ground, head down.
        image_index = 4;
        vx = 0;
        if (_p != noone && timer > 10) facing = (_p.x > x) ? 1 : -1;
        if (_g.frame mod 5 == 0) part_particles_create(_g.ps, x - facing * 30, y + hh, _g.pt_dust, 2);
        if (timer <= 0) { state = "charge"; xmas_world_sfx(_g.sfx.growl); }
        break;

    case "charge":
        image_index = 2 + (_g.frame div 4) mod 2;
        vx = facing * (7.6 + phase * 1.1);
        if (_g.frame mod 3 == 0) part_particles_create(_g.ps, x - facing * 40, y + hh, _g.pt_dust, 2);
        if ((facing < 0 && x <= arena_x1 + 6) || (facing > 0 && x >= arena_x2 - 6) || hit_wall != 0)
        {
            _g.shake(10);
            xmas_world_sfx(_g.sfx.bonk);
            vx = 0;
            if (--runs > 0) { facing = -facing; state = "aim"; timer = 20; }
            else
            {
                state = "stuck";
                timer = 150 - phase * 20;
                hits_down = 0;
                speak(["MY ANTLERS! STUCK!", "WHO PUT THAT SNOW THERE?", "THIS NEVER HAPPENED."]);
            }
        }
        break;

    case "stuck":
        image_index = 6;
        vx = 0;
        if (timer <= 0) { state = "stalk"; timer = 40 - phase * 8; }
        break;

    case "crouch":
        image_index = 4;
        vx = 0;
        if (_p != noone) facing = (_p.x > x) ? 1 : -1;
        if (timer <= 0)
        {
            // Onto the snake (with two, the further one now and then).
            var _t = target(irandom(2) == 0);
            state = "leap";
            vy = -13.5;
            vx = (_t != noone) ? clamp((_t.x + _t.vx * 20 - x) / 60, -9, 9) : 0;
            if (vx != 0) facing = sign(vx);
            xmas_world_sfx(_g.sfx.spring);
        }
        break;

    case "leap":
        image_index = 5;
        if (on_ground && vy >= 0)
        {
            vx = 0;
            slam((phase == 3) ? 2 : 1);
            if (--runs > 0) { state = "crouch"; timer = 16; }
            else { state = "slam"; timer = 46 - phase * 6; }
        }
        break;

    case "slam":
        // Getting his breath back: a good time to hit him.
        image_index = 1;
        vx = 0;
        if (timer <= 0) { state = "stalk"; timer = 64 - phase * 14; }
        break;

    case "nose":
        image_index = 8;
        vx = 0;
        if (_p != noone) facing = (_p.x > x) ? 1 : -1;
        if (timer <= 0)
        {
            var _t = target(shots mod 2 == 0);
            var _nx = x + facing * 94, _ny = y - 86;
            var _a = (_t != noone) ? point_direction(_nx, _ny, _t.x, _t.y) : ((facing > 0) ? 0 : 180);
            var _off = random_range(-34, 34);
            var _sp = 4 + phase * 0.6;
            var _o = shoot(spr_xmas_noseorb, _nx, _ny, lengthdir_x(_sp, _a + _off), lengthdir_y(_sp, _a + _off), 0);
            _o.curve = -_off / 45;      // (it bends round to where the snake is)
            _o.life = 200;
            xmas_world_sfx(_g.sfx.pop);
            timer = 20 - phase * 3;
            if (--shots <= 0)
            {
                // The last third: a whole ring of them to finish.
                if (phase == 3) for (var _i = 0; _i < 9; _i++) { var _r = shoot(spr_xmas_noseorb, _nx, _ny, lengthdir_x(3.6, _i * 40), lengthdir_y(3.6, _i * 40), 0); _r.life = 200; }
                state = "stalk";
                timer = 74 - phase * 14;
            }
        }
        break;

    case "howl":
        image_index = 8;
        vx = 0;
        if (timer mod 12 == 0 && timer > 20)
        {
            // One over a snake, one anywhere.
            var _t = target((timer div 12) mod 2 == 0);
            for (var _i = 0; _i < 2; _i++)
            {
                var _ix = (_i == 0 && _t != noone) ? _t.x + random_range(-20, 20) : random_range(arena_x1, arena_x2);
                var _c = shoot(spr_xmas_icicle, _ix, foot_y - 360, 0, 0.5, 0.09 + phase * 0.02);
                _c.spin = false;
                _c.image_angle = 0;
            }
        }
        if (timer <= 0) { state = "stalk"; timer = 60 - phase * 12; }
        break;

    case "sky":
        // Up through the air, to and fro, dropping ornaments that aren't for the tree.
        image_index = 2 + (_g.frame div 5) mod 2;
        _grav = false;
        y = lerp(y, foot_y - 262, 0.06);
        vy = 0;
        vx = facing * 7.5;
        if (_g.frame mod 3 == 0) part_particles_create_colour(_g.ps, x - facing * 50, y + 40, _g.pt_spark, make_colour_hsv(irandom(255), 170, 255), 2);
        if (y < foot_y - 200 && _g.frame mod 15 == 0)
        {
            var _b = shoot(spr_xmas_ornament, x, y + 50, vx * 0.25, 1, 0.16);
            _b.image_angle = 0;
            xmas_world_sfx(_g.sfx.throw_);
        }
        // (The level's end stops him a little before the end of his arena.)
        if ((facing < 0 && x <= arena_x1 + 8) || (facing > 0 && x >= arena_x2 - 8) || hit_wall == facing)
        {
            facing = -facing;
            if (--runs <= 0)
            {
                state = "dive";
                timer = 30;
                vx = 0;
                xmas_world_sfx(_g.sfx.charge);
            }
        }
        break;

    case "dive":
        // Hangs there for a moment, then comes down on a snake.
        image_index = 5;
        _grav = false;
        if (timer > 0) { vx = 0; vy = 0; if (_p != noone) facing = (_p.x > x) ? 1 : -1; break; }
        if (timer == 0)
        {
            var _tx = (_p != noone) ? _p.x : home_x;
            vy = 12;
            vx = clamp((_tx - x) / ((foot_y - hh - y) / 12), -14, 14);
        }
        if (on_ground)
        {
            slam(2);
            vx = 0;
            state = "stuck";
            timer = 110;
            hits_down = 0;
            speak(["OOF. MY KNEES.", "I MEANT TO DO THAT."]);
        }
        break;
}
if (_grav) vy = min(vy + gravity_pull, 11);
var _vx = vx;
entity_move();
if (state == "leap" && on_ground) vy = 0;
if (state == "dive" && !on_ground) vx = _vx;
x = clamp(x, arena_x1, arena_x2);
