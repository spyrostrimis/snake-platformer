/// Parent of the bosses (a child of obj_enemy, so the tongue, the ball and stomps all reach it).
/// A boss guards the end of a level and holds one letter of the secret word: beat it to get it.
event_inherited();
image_speed = 0;
boss_name = "BOSS";
hp_max = 8;
hp = hp_max;
active = false;       // wakes up when the snake comes close
hurt_t = 0;           // flashing and safe after each hit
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
kill = function(_dmg = 1, _by = noone)
{
    if (hurt_t > 0) return;
    var _g = obj_game;
    // Asleep, but a snake in its arena is hitting it: it wakes up (it should have already).
    if (!active)
    {
        if (in_arena_snake() == noone) return;
        if (_g.net_mode != "client") { active = true; _g.boss_start(id); }
    }
    hurt_t = 50;
    _g.play_sfx(_g.sfx.boss_hit);
    _g.burst(x, y - 10, make_colour_rgb(255, 230, 90), 10);
    // Online, the joiner's hit goes to the host, which keeps the boss's health.
    if (_g.net_mode == "client") { _g.net_event({ t: "hit", i: net_id, d: _dmg }); return; }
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

/// Throws a projectile (sprite _spr) with velocity (_vx, _vy) and gravity _grav.
shoot = function(_spr, _x, _y, _vx, _vy, _grav)
{
    var _h = instance_create_layer(_x, _y, "Instances", obj_hazard);
    _h.sprite_index = _spr;
    _h.vx = _vx;
    _h.vy = _vy;
    _h.grav = _grav;
    _h.net_id = obj_game.net_next_id++;
    return _h;
};

/// True while landing on this boss hurts the snake instead of the boss (the wild cat's
/// bristling fur). Bosses override it; by default a stomp always counts.
spiky_back = function() { return false; };

/// How hard a stomp throws the snake off sideways (0: it just bounces straight up). A boss
/// hanging in the air sets it, so a snake can't keep bouncing on it.
stomp_throw = 0;

/// True while touching this boss doesn't hurt snake _p (Granitor stuck in honey; the dragon
/// anywhere but his body and head). Bosses override it.
touch_safe = function(_p = noone) { return false; };

/// True while landing on this boss stings (the snake is thrown off), without making the rest
/// of it more dangerous to touch. Bosses override it.
stomp_stings = function() { return false; };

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
