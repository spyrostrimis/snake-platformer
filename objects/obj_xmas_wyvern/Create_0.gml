/// A Proud Wyvern: made of ice, and very pleased with the ornament it stole. It flies to and fro
/// over the tree. Hit by a snowball, it drops the ornament and flies away. But sometimes it swings
/// its tail in time and bats the snowball back at a snake, or darts out of its way; right after
/// that it's too busy admiring itself to do it again. (dir, lane and col are set when it's made.)
image_speed = 0;
base_y = y;
t = irandom(100);
var _have = 0;
with (obj_xmas_bigtree) _have = array_length(got);
spd = 2.6 + lane * 0.4 + _have * 0.15;          // quicker as the tree fills up
parry_odds = 0.17 + _have * 0.02;               // and better at parrying
avoid_odds = 0.26 + _have * 0.02;               // and at getting out of the way
parry_t = 0;            // steps left of a tail swing
parry_cd = 0;           // steps until it can swing again
avoid_t = 0;            // steps left of a dart up or down
avoid_to = 0;           // where to (from its own height)
avoid_y = 0;            // where it is on the way there and back
avoid_cd = 0;           // steps until it can do it again
quote = "";
quote_t = 0;
flee = false;           // off it goes, without its ornament
flee_t = 0;
if (!variable_instance_exists(id, "xid")) xid = obj_game.net_next_id++;     // online: the same number on both PCs
net_tx = x;             // online, joiner: where the host's is
net_ty = y;

speak = function(_lines) { quote = _lines[irandom(array_length(_lines) - 1)]; quote_t = 90; };

/// The snowball _s is coming: sometimes the tail goes up, sometimes it darts up or down, out of
/// the way. (It can't do the same again for a while, so a second ball soon after has better odds.)
guard = function(_s)
{
    var _r = random(1);
    if (_r < parry_odds)
    {
        if (parry_cd > 0) return;
        parry_t = 34;
        parry_cd = 150;
        xmas_world_sfx(obj_game.sfx.whip);
        return;
    }
    if (_r >= parry_odds + avoid_odds || avoid_cd > 0) return;
    // Which way? Away from where the ball will be when it gets here; never out of sight.
    var _time = min(26, abs(x - _s.x) / max(1, abs(_s.vx - dir * spd)));
    var _ball = _s.y + _s.vy * _time + 0.5 * CANNON_GRAVITY * _time * _time;
    var _up = _ball >= y;
    if (_up && base_y - 78 < obj_xmas_skyzone.floor_y - 380) _up = false;
    avoid_to = _up ? -78 : 78;
    avoid_t = 26;
    avoid_cd = 120;
    xmas_world_sfx(obj_game.xmas.sfx.whizz);
    if (irandom(1) == 0) speak(["MISSED ME!", "NICE TRY!", "TOO EASY!", "I SAW THAT COMING!"]);
};

/// The tail meets the snowball _s: back it goes, at the nearest snake.
bat_back = function(_s)
{
    var _g = obj_game;
    var _p = instance_exists(_s.by) ? _s.by : instance_nearest(x, y, obj_player);
    _s.hostile = true;
    _s.life = 300;
    var _time = 52;
    var _tx = (_p != noone) ? _p.x : x, _ty = (_p != noone) ? _p.y : y + 300;
    _s.vx = (_tx - _s.x) / _time;
    _s.vy = (_ty - _s.y - 0.5 * CANNON_GRAVITY * _time * _time) / _time;
    xmas_world_sfx(_g.sfx.parry);
    _g.burst(_s.x, _s.y, make_colour_rgb(200, 240, 255), 14);
    speak(["HMPH! TOO SLOW!", "MY TAIL IS PERFECT!", "RETURN TO SENDER!", "HOW RUDE!", "I'M TOO PRETTY FOR THIS!"]);
};

/// Hit by a snowball: it lets go of the ornament, which falls, and flies away in a huff. It
/// comes back with another one if the tree still needs some (see obj_xmas_bigtree).
drop_it = function(_by)
{
    var _g = obj_game;
    part_particles_create_colour(_g.ps, x, y, _g.pt_rock, make_colour_rgb(170, 225, 255), 8);
    _g.burst(x, y, make_colour_rgb(190, 235, 255), 18);
    xmas_world_sfx(_g.sfx.boss_hit);
    _g.add_score(750, x, y - 30, _by);
    xmas_make(x, y + 34, obj_xmas_ornament, { image_index: col, by: _by });
    xmas_net_tell({ t: "xorn", x: x, y: y + 34, c: col });
    fly_off(["OW! MY ORNAMENT!", "HOW DARE YOU!", "MY TAIL! MY PRIDE!", "FINE! KEEP IT!", "I'M TELLING SANTA!"]);
};

/// Off it goes, up and away, without an ornament.
fly_off = function(_lines)
{
    flee = true;
    flee_t = 0;
    parry_t = 0;
    speak(_lines);
};
