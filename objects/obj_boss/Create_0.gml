/// Parent of the bosses (a child of obj_enemy, so the tongue, the ball and stomps all reach it).
/// A boss guards the end of a level and holds one letter of the secret word: beat it to get it.
event_inherited();
image_speed = 0;
boss_name = "BOSS";
hp_max = 8;
hp = hp_max;
active = false;       // wakes up when the snake comes close
hurt_t = 0;           // safe after each hit (it shows only the white of the hit itself)
safe_time = 50;       // how long that is after a hit (some bosses make it longer: see safe_for)
stomp_safe_mult = 2;  // ...after a stomp: twice as long (safe_for's longer times too)
last_blow = "";       // the last hit: "tongue", "stomp" or "" (anything else)
just_hit_time = 20;   // for this long after a hit, touching it doesn't hurt a snake (unless it attacks): see just_hit
tongue_blow = false;  // (online, host) the joiner's hit being dealt now is a tongue lash
stomp_blow = false;   // the hit being dealt now is a stomp (the snake's boss_strike; online, the joiner's)
hit_flash_at = -100;  // obj_game.frame of the last hit: solid white for a moment after it
hit_flash_time = 6;    // how long that solid white lasts
state = "idle";
timer = 0;
ch = "?";             // the letter it drops (obj_game sets it)
points = 5000;
music = "mus_boss.ogg";  // every boss fight has the same theme
arena_x1 = x - 360;   // how far it may roam (the level sets these)
arena_x2 = x + 160;
gravity_pull = 0.45;
orb_dy = 74;          // (no longer drawn: the letter only shows once the boss is beaten)

/// True if snake _p is in this boss's area (its arena, about level with the boss).
snake_in_arena = function(_p)
{
    return instance_exists(_p) && !_p.hidden && _p.x > arena_x1 - 16 && _p.x < arena_x2 + 16 && abs(_p.y - y) < 240;
};

/// A snake in the boss area, or noone. The boss wakes only when one arrives there.
in_arena_snake = function()
{
    var _r = noone;
    with (obj_player) if (_r == noone && other.snake_in_arena(id)) _r = id;
    return _r;
};

/// Each hit takes _dmg health; after the last one the boss bursts and drops its letter.
/// After a hit it has a safe time (hurt_t; some bosses make it longer when they answer the
/// hit): nothing hurts it until that's over.
net_hit_t = -100;     // joiner: when it last told the host of a hit (not every step of a lash)
hit_landed = false;   // set when a hit counts (online, the joiner's: when it goes to the host); see the snake's boss_strike
strike_blow = false;  // the hit being dealt now is a stomp or a boost (boss_strike: it thuds itself if it doesn't count)
safe_ping_at = -100;  // obj_game.frame of the last ting of a hit in its safe time
kill = function(_dmg = 1, _by = noone)
{
    if (hurt_t > 0)
    {
        // In its safe time the hit doesn't count, but the snake hears it struck: a ting (once a
        // lash, not every step of it). A stomp or a boost thuds instead (see boss_strike). Only
        // this PC's own snakes' hits: online, the other one hears its own.
        var _local = !instance_exists(_by) || !variable_instance_exists(_by, "remote") || !_by.remote;
        if (!strike_blow && _local && obj_game.frame - safe_ping_at >= 12)
        {
            safe_ping_at = obj_game.frame;
            obj_game.play_sfx(obj_game.sfx.parry);
        }
        return;
    }
    var _g = obj_game;
    var _tongue = is_array(tongue_hit) || tongue_blow;
    var _blow = _tongue ? "tongue" : (stomp_blow ? "stomp" : "");
    // Asleep, but a snake in its arena is hitting it: it wakes up (it should have already).
    if (!active)
    {
        if (in_arena_snake() == noone) return;
        if (_g.net_mode != "client") { active = true; _g.boss_start(id); }
    }
    // Online, the joiner's hit goes to the host, which keeps the boss's health. It only shows
    // here once the host counts it (its "bhit"), so a hit the host turns down (the other snake
    // got there first) never shows.
    if (_g.net_mode == "client")
    {
        if (_g.frame - net_hit_t < (_tongue ? safe_time : 20)) return;
        net_hit_t = _g.frame;
        hit_landed = true;
        _g.net_event({ t: "hit", i: net_id, d: _dmg, tg: _tongue ? 1 : 0, st: (_blow == "stomp") ? 1 : 0 });
        return;
    }
    hit_landed = true;
    if (_blow == "stomp") hurt_t = safe_time * stomp_safe_mult;
    else hurt_t = safe_time;
    last_blow = _blow;
    hit_flash_at = _g.frame;
    _g.play_sfx(_g.sfx.boss_hit);
    _g.burst(x, y - 10, make_colour_rgb(255, 230, 90), 10);
    hp -= _dmg;
    if (_g.net_mode == "host")
    {
        var _st = stats_of(_by);
        _g.net_event({ t: "bhit", i: net_id, by: is_undefined(_st) ? 0 : _st.pid });
    }
    if (hp <= 0)
    {
        _g.burst(x, y - 10, make_colour_rgb(255, 120, 80), 40);
        _g.burst(x, y - 10, make_colour_rgb(120, 255, 140), 30);
        _g.add_score(points, x, y - 50, stats_of(_by));
        // The letter appears at the snake's head height, easy to grab.
        var _l = instance_create_layer(x, y + 12, "Instances", obj_letter);
        _l.ch = ch;
        _g.net_spawned(_l, "letter");
        _g.boss_defeated(boss_name);
        if (_g.net_mode == "host") _g.net_event({ t: "kill", i: net_id });
        instance_destroy();
    }
};

/// True while the boss is drawn white this frame: for a moment just after a hit (its safe time
/// after that doesn't show).
flash_white = function()
{
    return obj_game.frame - hit_flash_at < hit_flash_time;
};

/// True for a moment after a hit (just_hit_time; obj_game.frame, so both PCs agree online):
/// touching the boss doesn't hurt a snake then, unless it's doing a special move.
just_hit = function()
{
    return obj_game.frame - hit_flash_at < just_hit_time;
};

/// A boss that answers a hit (bristles, reels, curls up) stays safe _n frames from it (twice
/// that after a stomp).
safe_for = function(_n)
{
    hurt_t = max(hurt_t, (last_blow == "stomp") ? _n * stomp_safe_mult : _n);
};

/// The part of its picture that flashes white when it's hit: where a boss that can only be hit
/// in one place takes its hits (Ignaroth's tail club). [left, top, right, bottom] in the
/// sprite's pixels for the frame it shows now; undefined: the whole boss flashes. Bosses with
/// such a spot override it.
flash_part = function() { return undefined; };

/// Draws the part _part ([left, top, right, bottom], see flash_part) of sprite _spr, frame _img,
/// in solid white, right over the same sprite drawn at (_x, _y) with scale (_xs, _ys) (no angle).
draw_flash_part = function(_spr, _img, _x, _y, _xs, _ys, _part)
{
    var _l = _part[0];
    var _t = _part[1];
    var _dx = _x + (_l - sprite_get_xoffset(_spr)) * _xs;
    var _dy = _y + (_t - sprite_get_yoffset(_spr)) * _ys;
    gpu_set_fog(true, c_white, 0, 0);
    draw_sprite_part_ext(_spr, _img, _l, _t, _part[2] - _l, _part[3] - _t, _dx, _dy, _xs, _ys, c_white, 1);
    gpu_set_fog(false, c_white, 0, 0);
};

/// Throws a projectile (sprite _spr) with velocity (_vx, _vy) and gravity _grav.
shoot = function(_spr, _x, _y, _vx, _vy, _grav)
{
    var _h = instance_create_layer(_x, _y, "Instances", obj_hazard);
    _h.sprite_index = _spr;
    _h.vx = _vx;
    _h.vy = _vy;
    _h.grav = _grav;
    _h.boss_shot = true;
    _h.net_id = obj_game.net_next_id++;
    return _h;
};

/// True if a tongue lashing out from (_mx, _my) to (_tip, _my) touches this boss: near its
/// middle (within its half-height of it), as for any creature. A boss with a part sticking out
/// (Ignaroth's tail club) adds it.
tongue_touches = function(_mx, _my, _tip)
{
    return point_segment_distance(x, y, _mx, _my, _tip, _my) < hh + 4;
};
tongue_hit = undefined;   // while a tongue's hit is dealt: [mouth x, mouth y, tip x] (for kill)

/// True while landing on this boss, or boosting into it, hurts the snake instead of the boss
/// (spiky, rolling or charged). Bosses override it; by default a stomp or a boost always counts.
spiky_back = function() { return false; };

/// Its special moves: the states (attacks and their wind-ups) in which touching it hurts even
/// in its safe time after a hit. Just standing, walking or flying about, or reeling from a
/// hit, it doesn't. Each boss lists its own.
attack_states = [];
net_attacking = false;  // joiner: the host's is_attacking() (state isn't shared online)
is_attacking = function()
{
    if (obj_game.net_mode == "client") return net_attacking;
    return array_contains(attack_states, state);
};

/// True while touching this boss doesn't hurt snake _p (Granitor stuck in honey; the dragon
/// anywhere but his body and head). Bosses override it.
touch_safe = function(_p = noone) { return false; };

/// The angle to draw the sprite at (the mole spins while it rolls). It may only use what
/// online play shares (x, y, facing, image_index), so both PCs agree.
draw_angle = function() { return 0; };

/// Faces the nearest snake; returns the horizontal distance to it.
face_player = function()
{
    var _p = instance_nearest(x, y, obj_player);
    if (_p == noone) return 9999;
    facing = (_p.x >= x) ? 1 : -1;
    return abs(_p.x - x);
};
