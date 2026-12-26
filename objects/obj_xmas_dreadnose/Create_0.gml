/// DREADNOSE, the evil reindeer, and the last boss of Winter Wonderland: he holds the last letter.
/// He sleeps in a lair of northern lights that nothing gets through (asleep), until the tree
/// has its ornaments and the Great Bell rings (see obj_xmas_ctrl's bell_scene).
///   Charge: lowers his antlers and gallops across the arena (jump over him, or stand up high);
///           landing on the antlers hurts. At the end they stick in the snow: hit him then.
///   Leap:   jumps at a snake; where he lands, waves of ice run along the ground both ways.
///   Nose:   burning orbs from his nose, that turn after the snakes. Parry them back at him.
///   Howl:   (from two thirds of his health) icicles come down all over the arena.
///   Sky:    (in the last third) gallops through the air dropping explosive ornaments, then dives.
/// Each third of his health he loses makes him faster and angrier. No blow takes more than 3.
event_inherited();
boss_name = "DREADNOSE";
hp_max = 18;
hp = hp_max;
points = 30000;
hw = 44;
hh = 56;
facing = -1;
asleep = true;          // in his lair, behind the shield
shield = 1;             // how much of the shield is still there
home_x = x;
foot_y = y + hh;
state = "stalk";        // stalk | aim | charge | stuck | crouch | leap | slam | nose | howl | sky | dive
attack_states = ["aim", "charge", "crouch", "leap", "nose", "howl", "sky", "dive"];
timer = 70;
last_attack = "";
last_hp = hp;
phase = 1;
runs = 0;               // charges (or flights) left
shots = 0;
alone_t = 0;
hits_down = 0;          // hits taken while stuck
quote = "";
quote_t = 0;
bump_t = [0, 0];        // per snake: steps until the shield speaks to it again
arena_x1 = x - 560;
arena_x2 = x + 700;            // (to the end of the level: no safe place behind the bell)

#macro DREAD_SHIELD 176     // how far the shield reaches to each side

speak = function(_lines) { quote = _lines[irandom(array_length(_lines) - 1)]; quote_t = 110; };

is_harmless = function() { return asleep; };
/// (Level with where he stands, not where he is: flying, he still sees the snakes on the ground.)
snake_in_arena = function(_p)
{
    return !asleep && shield <= 0 && instance_exists(_p) && !_p.hidden && _p.x > arena_x1 - 16 && _p.x < arena_x2 + 16 && abs(_p.y - (foot_y - hh)) < 240;
};
spiky_back = function() { return state == "charge" || state == "sky"; };
touch_safe = function(_p = noone) { return asleep || !active || state == "stuck"; };

/// The shield turns every snake back, however high it jumps. (Called by obj_xmas_ctrl after
/// the snakes' own moves.)
hold_shield = function()
{
    if (shield <= 0) return;
    var _g = obj_game;
    for (var _k = 0; _k < 2; _k++) if (bump_t[_k] > 0) bump_t[_k]--;
    with (obj_player)
    {
        if (remote || abs(x - other.home_x) >= DREAD_SHIELD + hw) continue;
        var _side = (x < other.home_x) ? -1 : 1;
        x = other.home_x + _side * (DREAD_SHIELD + hw);
        if (sling == "flying") sling_end();
        vx = _side * 4.5;
        boost_t = 0;
        for (var _i = 0; _i < 7; _i++) part_particles_create_colour(_g.ps, other.home_x + _side * DREAD_SHIELD, y + random_range(-40, 20), _g.pt_spark, make_colour_hsv(80 + irandom(120), 170, 255), 1);
        if (other.bump_t[pid] > 0) continue;
        other.bump_t[pid] = 210;
        _g.play_sfx(_g.sfx.rebound);
        _g.say("IT IS NOT A CHRISTMAS, WITHOUT A CHRISTMAS TREE", 170, stats);
    }
};

/// The bell rang: the shield breaks and he wakes up.
wake = function()
{
    if (!asleep) return;
    var _g = obj_game;
    asleep = false;
    shield = 0;
    state = "stalk";
    timer = 60;
    for (var _i = 0; _i < 60; _i++)
    {
        var _a = _i * 3;
        part_particles_create_colour(_g.ps, home_x + lengthdir_x(DREAD_SHIELD, _a), foot_y + lengthdir_y(DREAD_SHIELD * 1.1, _a), _g.pt_spark, make_colour_hsv(80 + (_i * 2), 170, 255), 3);
    }
    xmas_sfx("glass");
    xmas_world_sfx(obj_game.xmas.sfx.howl);
    _g.shake(24);
};

base_kill = kill;
kill = function(_dmg = 1, _by = noone)
{
    var _g = obj_game;
    if (asleep) return;
    // At full gallop his antlers turn away anything but a snake shot from the slingshot.
    if (state == "charge" && _dmg <= 1)
    {
        if (_g.frame mod 6 == 0) { _g.play_sfx(_g.sfx.clank); _g.burst(x + facing * 60, y - 20, c_white, 6); }
        return;
    }
    var _x = x, _y = y, _foot = y + hh, _low = foot_y - 26;
    base_kill(min(_dmg, 3), _by);
    if (hp > 0 || xmas_net_joiner()) return;
    // His letter comes down to where a snake can reach it, even if he was up in the air.
    var _nid = -1;
    with (obj_letter) if (x == _x && abs(y - (_y + 12)) < 2) { y = _low; base_y = _low; ystart = _low; _nid = net_id; }
    with (obj_hazard) instance_destroy();
    _g.shake(20);
    var _spot = _x + ((_x > (arena_x1 + arena_x2) / 2) ? -90 : 90);
    while (_foot < obj_game.lvl_h * TILE && !is_blocking(tile_at(_spot, _foot + 2))) _foot += 2;
    with (obj_xmas_ctrl) deer_freed(_x, _foot, _spot);
    xmas_net_tell({ t: "xdeer", i: _nid, low: _low, x: _x, f: _foot, s: _spot });
};

/// His next attack: any he knows by now, but never the same twice in a row.
choose_attack = function()
{
    var _all = ["charge", "leap", "nose"];
    if (phase >= 2) array_push(_all, "howl", "charge");
    if (phase >= 3) array_push(_all, "sky");
    var _pick = "";
    do { _pick = _all[irandom(array_length(_all) - 1)]; } until (_pick != last_attack);
    last_attack = _pick;
    begin_attack(_pick);
};

begin_attack = function(_a)
{
    var _g = obj_game;
    vx = 0;
    switch (_a)
    {
        case "charge":
            state = "aim";
            timer = 44 - phase * 6;
            runs = phase;
            speak(["RUN, LITTLE WORMS!", "MEET MY ANTLERS!", "OUT OF MY SNOW!"]);
            xmas_world_sfx(_g.sfx.charge);
            break;
        case "leap":
            state = "crouch";
            timer = 26 - phase * 4;
            runs = phase;
            break;
        case "nose":
            state = "nose";
            timer = 34;
            shots = 2 + phase * 2;
            speak(["MY NOSE IS SO BRIGHT!", "FEEL THE GLOW!", "RED ALERT!"]);
            xmas_world_sfx(_g.sfx.growl);
            break;
        case "howl":
            state = "howl";
            timer = 100;
            speak(["LET IT SNOW! LET IT HURT!", "WINTER IS MINE!"]);
            xmas_world_sfx(obj_game.xmas.sfx.howl);
            break;
        case "sky":
            state = "sky";
            runs = 3;
            timer = 0;
            speak(["UP, UP AND ON YOUR HEADS!", "NO SLEIGH CAN HOLD ME!"]);
            xmas_world_sfx(obj_game.xmas.sfx.jingle);
            break;
    }
};

/// The snake he goes for: the nearest, or with _other the one further away (if there are two).
target = function(_other = false)
{
    var _near = noone, _far = noone;
    with (obj_player)
    {
        if (!other.snake_in_arena(id)) continue;
        if (_near == noone) { _near = id; _far = id; }
        else if (abs(x - other.x) < abs(_near.x - other.x)) _near = id;
        else _far = id;
    }
    return _other ? _far : _near;
};

/// He lands: the ground shakes and waves of ice run along it both ways.
slam = function(_waves)
{
    var _g = obj_game;
    _g.shake(12);
    xmas_world_sfx(_g.sfx.smash);
    xmas_world_sfx(obj_game.xmas.sfx.boom);
    part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 18);
    for (var _i = 0; _i < _waves; _i++) for (var _d = -1; _d <= 1; _d += 2)
    {
        var _w = shoot(spr_xmas_frostwave, x + _d * 40, foot_y - 7, _d * (5.2 + phase * 0.5 - _i * 2), 0, 0);
        _w.spin = false;
        _w.image_angle = 0;
        _w.life = 150;
    }
};
