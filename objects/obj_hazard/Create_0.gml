/// A boss projectile (a cheese wedge or a feather). The boss sets sprite, vx, vy and grav.
/// Level 5 adds two that stay around after touching a snake: a rolling boulder (roll = true)
/// and the cobra's poison puddle.
vx = 0;
vy = 0;
grav = 0;
life = 360;
sway = false;
curve = 0;              // degrees a step it turns as it flies (the jellyfish queen's spiral sparks)
spin = true;            // tumbles as it flies (the mole's shockwave sets this false)
image_speed = 0;
image_angle = random(360);
t = random(10);
net_id = -1;            // online: the same number on both PCs
boss_shot = false;      // thrown by a boss (obj_boss.shoot sets it): its hit shows the red star

/// True if this is a boss's projectile. (Online, the joiner's copies don't know who threw them:
/// while a boss is awake, they count as its.)
from_boss = function()
{
    if (boss_shot) return true;
    var _b = obj_game.boss;
    return net_mirror() && instance_exists(_b) && _b.active;
};
net_tx = x;             // joiner: where the host says it is
net_ty = y;

// Parried by a snake's tail shield: it flies back the way it came, as fast, and from then on
// hits creatures and bosses instead of snakes.
reflected = false;
reflect_by = noone;     // the snake that parried it (it gets the points)
reflect_key = "";       // which parry of which snake sent it back

// The crab's banknote flies out like a boomerang (boomer: the side it was thrown to, 1 or -1)
// and turns back towards where it was thrown from.
boomer = 0;
home_x = x;

// The wasp hive's whirlwind spins along the sand (vx), turning back at walls and at the edges
// of the hive's beach (wx1..wx2), and stays after touching a snake.
whirl = false;
wx1 = -100000;
wx2 = 100000;

// A boulder rolls along the floor like a creature (entity_move needs these).
roll = false;
hw = 16;
hh = 16;
on_ground = false;
hit_wall = 0;
hit_ceiling = false;
drop_through = false;

/// Boulders, poison puddles and whirlwinds hurt a snake but stay (or keep rolling) afterwards.
/// Only looks at the sprite, so it works the same on both PCs.
lasts = function() { return sprite_index == spr_boulder || sprite_index == spr_puddle || sprite_index == spr_whirl; };

/// True if snake _p, rolled up or boosting, swats this away (not pollen: it clings to a ball too).
swatted_by = function(_p) { return _p.ball && sprite_index != spr_pollen; };

/// Its box: [half its width, half its height], by its sprite.
touch_box = function()
{
    var _sw = 7;
    var _sh = 7;
    if (sprite_index == spr_boulder) { _sw = 16; _sh = 16; }
    else if (sprite_index == spr_puddle) { _sw = 22; _sh = 6; }
    else if (sprite_index == spr_banknote) { _sw = 13; _sh = 9; }
    else if (sprite_index == spr_wasp_arrow) { _sw = 12; _sh = 7; }
    else if (sprite_index == spr_whirl) { _sw = 18; _sh = 40; }
    else if (sprite_index == spr_missile) { _sw = 6; _sh = 16; }
    else if (sprite_index == spr_bomb) { _sw = 9; _sh = 9; }
    else if (sprite_index == spr_honey) { _sw = 9; _sh = 8; }
    else if (sprite_index == spr_pollen) { var _m = mask_box(spr_pollen); _sw = _m.hw; _sh = _m.hh; }     // (its Collision Mask)
    return [_sw, _sh];
};

/// True if snake _p overlaps this.
touches = function(_p)
{
    var _b = touch_box();
    return abs(_p.x - x) < _p.hw + _b[0] && abs(_p.y - y) < _p.hh + _b[1];
};

/// If snake _p's tail shield is up and covers this, it's parried: it turns round and flies back
/// the way it came, just as fast. Returns true if it was.
parry_reflect = function(_p)
{
    if (reflected || !_p.parry_covers(x, y)) return false;
    _p.parry_block(x, y);
    reflected = true;
    reflect_by = _p.id;
    reflect_key = string(_p.id) + ":" + string(_p.parry_count);
    vx = -vx;
    vy = -vy;
    curve = -curve;
    boomer = 0;             // (a banknote flies straight back, no boomerang)
    life = max(life, 150);
    return true;
};

/// A parried projectile ran into a creature or a boss: it hits it, even one only a boost can
/// hurt (a skeleton, Rex Bonejaw: his own rocks and shockwaves sent back crack his bones). It
/// counts wherever it touches (the body's box or its picture), and a boss's safe
/// time after a hit doesn't turn it away, once per parry: if one parry sent back several (a
/// fan of hairballs), only the first to land skips the safe time, so a volley can't hit a boss
/// again and again. Returns true if it struck something (and is gone).
reflect_strike = function()
{
    var _g = obj_game;
    var _struck = noone;
    var _hx = x;
    var _hy = y;
    with (obj_enemy)
    {
        if (_struck != noone || is_harmless()) continue;
        var _in_box = abs(x - _hx) < hw + 8 && abs(y - _hy) < hh + 8;
        var _in_pic = sprite_index != -1 && _hx > bbox_left - 6 && _hx < bbox_right + 6 && _hy > bbox_top - 6 && _hy < bbox_bottom + 6;
        if (_in_box || _in_pic) _struck = id;
    }
    if (_struck == noone) return false;
    var _by = reflect_by;
    var _key = reflect_key;
    with (_struck)
    {
        if (object_is_ancestor(object_index, obj_boss) && reflect_last != _key) { hurt_t = 0; reflect_last = _key; }
        kill(1, _by);
    }
    _g.burst(x, y, c_white, 8);
    instance_destroy();
    return true;
};

/// A parried boulder rolling back: it flattens every creature it rolls into, skeletons too,
/// and keeps rolling. A boss it rolls into takes one hit (once per boulder, even in its safe
/// time).
rolled = [];            // what this boulder already ran over
reflect_sweep = function()
{
    var _hx = x;
    var _hy = y;
    var _hit = [];
    var _done = rolled;
    with (obj_enemy)
    {
        if (is_harmless() || array_contains(_done, id)) continue;
        var _in_box = abs(x - _hx) < hw + 14 && abs(y - _hy) < hh + 14;
        var _in_pic = sprite_index != -1 && _hx > bbox_left - 12 && _hx < bbox_right + 12 && _hy > bbox_top - 12 && _hy < bbox_bottom + 12;
        if (_in_box || _in_pic) array_push(_hit, id);
    }
    var _by = reflect_by;
    for (var _i = 0; _i < array_length(_hit); _i++)
    {
        var _e = _hit[_i];
        array_push(rolled, _e);
        obj_game.burst(x, y, c_white, 8);
        with (_e)
        {
            if (object_is_ancestor(object_index, obj_boss)) { hurt_t = 0; kill(1, _by); }
            else kill(max(1, hits), _by);
        }
    }
};

/// Snake _p ran into a boulder or a puddle: a boosting snake smashes a boulder (returns
/// true: the boulder is gone), anything else hurts the snake (if it isn't flashing already).
/// A parried boulder rolls back the other way and leaves snakes alone.
lasting_hit = function(_p)
{
    if (reflected) return false;
    if (roll && _p.parry_covers(x, y))
    {
        _p.parry_block(x, y);
        reflected = true;
        reflect_by = _p.id;
        reflect_key = string(_p.id) + ":" + string(_p.parry_count);
        vx = -vx;
        return false;
    }
    if (sprite_index == spr_boulder && _p.boost_t > 0)
    {
        part_particles_create(obj_game.ps, x, y, obj_game.pt_rock, 12);
        obj_game.play_sfx(obj_game.sfx.smash);
        return true;
    }
    if (_p.invuln == 0) with (_p) take_hit(sign(x - other.x), other.id, other.from_boss());
    return false;
};
