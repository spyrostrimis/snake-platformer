/// MALVIRA, the imp queen, at the end of Emberbloom Fields: a great crowned imp. She works like
/// her imps: while the nearest snake has its back to her she's solid and creeps after it,
/// spitting fire up close; when it turns to face her she covers her eyes and fades away (a
/// ghost: nothing touches her, and she can't hurt anyone). But every few seconds she stops to
/// cast a spell, faced or not: then she glows, solid, until it's done, and she can be hit
/// (stomp, tongue, boost). Her spells, like the dragon's fire: fans of fireballs at the snake,
/// rings, spirals, and a rain of fire from above. Each hit, she vanishes and turns up behind the
/// snake. Two snakes: one can turn its back on her as bait while the other strikes.
/// Frames: floating (two), casting, hurt, shy (faded). is_harmless() only uses image_index.
event_inherited();
boss_name = "MALVIRA";
hw = 34;
hh = 50;
hp_max = 10;
hp = hp_max;
attack_states = ["cast", "fire"];   // special moves: they hurt even in its safe time
points = 60000;
state = "stalk";        // stalk | cast | fire | vanish
timer = 150;
spit_cd = 60;
kind = 0;               // the spell she's casting
shots = 0;
ang = 0;
last_hp = hp;
ready = false;
ground_y = y + hh;
hover_y = y;
t = 0;
is_harmless = function() { return floor(image_index) == 4; };

/// A fireball from (_x, _y) at (_vx, _vy), falling with _grav.
fire = function(_x, _y, _vx, _vy, _grav)
{
    var _h = shoot(spr_fireball, _x, _y, _vx, _vy, _grav);
    _h.life = 260;
    return _h;
};

/// The last hit: she sinks to the ground, so her letter is in reach.
base_kill = kill;
kill = function(_dmg = 1, _by = noone)
{
    if (active && hurt_t == 0 && hp - _dmg <= 0 && obj_game.net_mode != "client")
    {
        obj_game.burst(x, y, make_colour_rgb(255, 90, 60), 30);
        y = ground_y - 40;
    }
    base_kill(_dmg, _by);
};
