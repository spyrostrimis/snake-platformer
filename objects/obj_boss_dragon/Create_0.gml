/// Ignaroth, the dragon of Cinder Canyon. He flies, and breathes fire four ways:
///   Rain: flies across the canyon dropping fireballs straight down.
///   Breath: swoops low and breathes a stream of fireballs across at a snake.
///   Rings: hovers, charges up, and bursts rings of fireballs out (two when angry).
///   Tail slam: turns his back, drops low and slams his spiked tail club down on a snake.
/// His scales are fireproof: only his tail can be hurt (tongue, stomp or boost the club, or
/// fling or shoot a snake into it); hits anywhere else just fizzle. After a tail slam the club
/// lies on the ground for a moment: the easiest time to hit it.
/// Touching his body or head hurts; his tail and wings don't.
/// Frames: flying (wings up), flying (wings down), breathing fire, tail slam, hurt.
event_inherited();
boss_name = "IGNAROTH";
hw = 150;               // a big box (it has to reach his tail club); see touch_safe
hh = 70;
hp_max = 14;
hp = hp_max;
attack_states = ["rain", "swoop", "breath", "ring", "tail_go", "tail"];   // special moves: they hurt even in its safe time
points = 70000;
facing = -1;
image_speed = 0;
state = "fly";          // fly | rain | swoop | breath | ring | tail_go | tail | rise | recoil
timer = 90;
last_hp = hp;
shots = 0;
t = 0;
ready = false;
ground_y = y + 200;
hover_y = y;
cam_lock_y = 0;         // the view stays high enough to keep him in sight (no zoom)
split_zoom = true;      // with the window split, each half zooms out to a full view's height (see obj_game's End Step)
tail_go_x = x;
f3_t = 0;               // steps his tail has been down (on each PC, for the club's strike)
fizzle_t = 0;

/// The tail club, as [x, y]: behind him; on the ground after a slam (frame 3).
tail_point = function()
{
    if (floor(image_index) == 3) return [x - facing * 132, y + 90];
    return [x - facing * 142, y - 10];
};

/// True if snake _p is touching his body or head (the parts that hurt).
near_body = function(_p)
{
    if (abs(_p.x - (x - facing * 4)) < 64 + _p.hw && abs(_p.y - (y + 8)) < 40 + _p.hh) return true;
    return point_distance(_p.x, _p.y, x + facing * 110, y - 45) < 34 + _p.hw;
};

/// Touching him only hurts at his body and head.
touch_safe = function(_p = noone)
{
    if (!instance_exists(_p)) return false;
    return !near_body(_p);
};

/// The tongue reaches his tail club too (it sticks out of his box, below him once it's down).
base_tongue_touches = tongue_touches;
tongue_touches = function(_mx, _my, _tip)
{
    var _tp = tail_point();
    return base_tongue_touches(_mx, _my, _tip) || point_segment_distance(_tp[0], _tp[1], _mx, _my, _tip, _my) < 40;
};

/// Hit, only his tail (from where it leaves his body to the club) flashes white: in the slam
/// frame it hangs down to the ground, in the others it sticks out straight behind him.
flash_part = function()
{
    if (floor(image_index) == 3) return [0, 100, 100, 200];
    return [0, 55, 104, 122];
};

/// Only a hit near the tail club counts (one hit, like any other): a lash where the tongue
/// reaches, anything else where the snake is. His last hit brings him down to the ground,
/// so the letter he holds lands where the snakes can get it. (Online, the joiner's PC has
/// already checked its own snake's hit, so the host takes it as it comes.)
base_kill = kill;
kill = function(_dmg = 1, _by = noone)
{
    var _g = obj_game;
    if (active && instance_exists(_by) && !(_by.object_index == obj_player && _by.remote))
    {
        var _tp = tail_point();
        var _far = is_array(tongue_hit)
            ? point_segment_distance(_tp[0], _tp[1], tongue_hit[0], tongue_hit[1], tongue_hit[2], tongue_hit[1]) >= 40
            : point_distance(_by.x, _by.y, _tp[0], _tp[1]) > 74;
        if (_far)
        {
            if (_g.frame - fizzle_t > 10)
            {
                fizzle_t = _g.frame;
                _g.play_sfx(_g.sfx.clank);
                _g.burst(_by.x + sign(x - _by.x) * 16, _by.y, make_colour_rgb(255, 160, 60), 6);
            }
            return;
        }
    }
    if (active && hurt_t == 0 && hp - _dmg <= 0 && _g.net_mode != "client") y = ground_y - 40;
    base_kill(_dmg, _by);
};

/// A fireball from (_x, _y) at (_vx, _vy), falling with _grav.
fire = function(_x, _y, _vx, _vy, _grav)
{
    var _h = shoot(spr_fireball, _x, _y, _vx, _vy, _grav);
    _h.life = 260;
    return _h;
};
