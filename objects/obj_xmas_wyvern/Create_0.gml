/// A Proud Wyvern: made of ice, and very pleased with the ornament it stole. It flies to and fro
/// over the tree. A snowball shatters it, and the ornament falls straight down. But sometimes it
/// swings its tail in time and bats the snowball back at a snake; right after that it's too
/// busy admiring itself to do it again. (dir, lane and col are set when it's made.)
image_speed = 0;
base_y = y;
t = irandom(100);
var _have = 0;
with (obj_xmas_bigtree) _have = array_length(got);
spd = 1.7 + lane * 0.35 + _have * 0.12;         // quicker as the tree fills up
parry_odds = 0.32 + _have * 0.05;               // and better at parrying
parry_t = 0;            // steps left of a tail swing
parry_cd = 0;           // steps until it can swing again
quote = "";
quote_t = 0;
flee = false;           // the tree is done: off it goes

speak = function(_lines) { quote = _lines[irandom(array_length(_lines) - 1)]; quote_t = 90; };

/// A snowball is coming: sometimes the tail goes up.
guard = function()
{
    if (parry_cd > 0 || random(1) >= parry_odds) return;
    parry_t = 34;
    parry_cd = 150;
    obj_game.play_sfx(obj_game.sfx.whip);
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
    _g.play_sfx(_g.sfx.parry);
    _g.burst(_s.x, _s.y, make_colour_rgb(200, 240, 255), 14);
    speak(["HMPH! TOO SLOW!", "MY TAIL IS PERFECT!", "RETURN TO SENDER!", "HOW RUDE!", "I'M TOO PRETTY FOR THIS!"]);
};

/// Shattered by a snowball: the ornament falls.
shatter = function(_by)
{
    var _g = obj_game;
    part_particles_create_colour(_g.ps, x, y, _g.pt_rock, make_colour_rgb(170, 225, 255), 26);
    _g.burst(x, y, make_colour_rgb(190, 235, 255), 40);
    _g.burst(x, y, c_white, 16);
    xmas_sfx("glass");
    _g.add_score(750, x, y - 30, _by);
    xmas_make(x, y + 34, obj_xmas_ornament, { image_index: col, by: _by });
    instance_destroy();
};
