/// The snake hero: runs, jumps, glides with a spinning tail, lashes its tongue and
/// curls into a ball. Its body trails along the path the head has taken.

snake_looks_init();     // everything its Draw event needs (shared with the partner: see scr_util)

hw = 10;                // collision box half-width
was_mud = false;        // the swamps: in sticky mud last step
mud_free = 0;           // steps left that the mud lets go (just spat out of it)
dash_mud = false;       // the red dash started in mud: it lifts the snake up and out
wriggle_cd = 0;         // steps until it can wriggle in the mud again
hh = 12;                // collision box half-height
hit_wall = 0;
hit_ceiling = false;
drop_through = false;
coyote = 0;             // frames left to jump after running off a ledge
jump_buffer = 0;        // frames a jump press is remembered before landing
copter_arm = false;     // Jump was pressed again in the air: the glide may start
// pid (0 or 1) is set by instance_create_layer before this runs.
stats = obj_game.pl[pid];   // this snake's score, lives, hearts, misses and checkpoint
skin = stats.skin;          // sprites and power of this snake
if (!variable_instance_exists(id, "remote")) remote = false;   // online: the other PC's snake
net_tx = x;                 // remote snake: where the other PC last said it was
net_ty = y;
safe_x = x;                 // the last safe spot it stood (or swam): out of lives, its
safe_y = y;                 // Snake Egg goes here (see obj_box_egg)
air_jump_ready = false; // red snake: the second jump is still available in this jump
boost_cd = 0;           // short wait after a boost before the next one
boost_ready = true;     // one boost per jump, refilled on landing
hop_t = 0;              // steps left in which a swipe can still turn a jump from the ground into the rocket (touch controls)
hop_y = 0;              // ... and where that jump began
boost_dir = 1;          // red dash direction
boost_speed = 9;        // red dash speed (pixels per frame)
sprung = false;         // rising from a spring: letting go of jump must not cut it short
ball_slow = 0;
tongue_t = 0;           // 0 = tongue in; counts up while it lashes out and back
was_swim = false;       // in water last step (for the splash)
inked = 0;              // hit by an octopus's ink: its screen is blotted for a while
boss_safe = noone;      // just boosted, flung or bounced off this boss: it can't hurt the snake...
boss_safe_t = 0;        // ...for this many more frames, while it bounces clear
jump_held = false;      // Jump held this step (a stomp bounces a bit higher)
honey_cd = 0;           // just wriggled free: honey can't stick again for a moment

// ---------- PARRY (Left Ctrl): the tail swings round as a shield, for a moment ----------
// The tail takes PARRY_WIND frames to swing round (not safe yet), then the shield is up for
// PARRY_TIME frames: it's for meeting an attack just as it lands, not for hiding behind. If it
// blocked anything, the snake stays safe PARRY_SAFE frames more after it drops, to get clear. The tail curls round the head on the side
// the snake faces; the longer the snake (each right letter eaten adds a piece), the further
// round it reaches (see parry_arc), and only hits from where it covers are turned away.
// While parrying (wind-up and shield) the snake holds still: on the ground it stops, in the air
// it hangs there.
// It can't attack (no tongue, no boost), and a parried creature is pushed back a little.
// A parried projectile flies back the way it came, just as fast, and hits creatures instead.
parry_blocked = false;  // the shield has blocked something in this parry
parry_air_used = false; // parried in the air: no more parries, glides or double jumps till it lands
parry_count = 0;        // parries so far (tells one parry's reflected projectiles from the next's)
parry_cd = 0;           // frames until it can parry again
parry_ting_t = 0;       // frames until a block rings and sparks again

/// True while nothing can hurt the snake from where the shield covers, or from anywhere in the
/// safe time after a block (for ink and honey, which don't go through take_hit).
parry_safe = function() { return parry_up() || parry_safe_t > 0; };

/// True if the tail shield is up and covers a hit coming from (_sx, _sy).
parry_covers = function(_sx, _sy)
{
    if (!parry_up()) return false;
    var _arc = parry_arc();
    if (_arc >= 360) return true;
    var _a = point_direction(x, y - 4, _sx, _sy);
    var _front = (facing > 0) ? 0 : 180;
    // (A little slack: the tail's pieces are round, so they reach a bit past the ends of the arc.)
    return abs(angle_difference(_a, _front)) <= _arc / 2 + 14;
};

/// The tail shield took a hit coming from (_sx, _sy): a ring and sparks where it struck.
parry_block = function(_sx, _sy)
{
    var _g = obj_game;
    parry_flash = 8;
    parry_blocked = true;
    if (parry_ting_t > 0) return;
    parry_ting_t = 10;
    var _a = point_direction(x, y - 4, _sx, _sy);
    var _px = x + lengthdir_x(PARRY_RADIUS, _a);
    var _py = y - 4 + lengthdir_y(PARRY_RADIUS, _a);
    _g.play_sfx(_g.sfx.parry);
    _g.burst(_px, _py, make_colour_rgb(200, 240, 255), 8);
    _g.burst(_px, _py, c_white, 4);
};

/// Knocks the creature _inst back, away from the snake (see parry_knock in obj_enemy).
parry_push = function(_inst)
{
    with (_inst) parry_knock((x >= other.x) ? 1 : -1);
};

// Movement tuning (pixels per frame at 60 frames a second).
run_accel = 0.35;
run_max = 3.3;
ball_max = 6.2;
gravity_pull = 0.45;
jump_speed = 11.4;      // rises ~138 px: clears 4 tiles (128 px) with room to spare
fall_max = 9;

/// Hurt by a creature or spikes: knocked back, blinking and safe for a moment.
/// _from is where the hit comes from, for the parry: the creature or hazard that hit it, or
/// [x, y]; left out, it's beside the snake, on the side away from _dir. _by_boss: the blow is a
/// boss's (its attack or its projectile; a boss passed as _from always counts), so a red comic
/// star shows where it landed. Returns true if it hurt.
take_hit = function(_dir = -facing, _from = noone, _by_boss = false)
{
    // (One player: while the partner is thrown, the snake can't move, so it can't be hurt.)
    if (instance_exists(obj_game.buddy_focus)) return false;
    if (invuln > 0 || snug == "fired" || sling == "flying") return false;    // the flung ball and the arrow can't be hurt
    if (parry_safe_t > 0) return false;                   // the safe time after a parry that blocked
    if (parry_up())
    {
        // The tail shield: it turns the hit away if it covers the side it comes from.
        var _sx = x - _dir * 20;
        var _sy = y - 4;
        var _src = noone;
        if (is_array(_from)) { _sx = _from[0]; _sy = _from[1]; }
        else if (_from != noone && instance_exists(_from)) { _src = _from; _sx = _from.x; _sy = _from.y; }
        if (parry_covers(_sx, _sy))
        {
            parry_block(_sx, _sy);
            if (_src != noone && object_is_ancestor(_src.object_index, obj_enemy)) parry_push(_src);
            return false;
        }
    }
    if (sling != "" && sling != "call") sling_end();                    // a hit breaks the bow (or drops the arrow)
    if (snug != "" && snug != "call") snug_end();   // a hit breaks SNUG-ATTACK
    if (!is_array(_from) && _from != noone && instance_exists(_from) && object_is_ancestor(_from.object_index, obj_boss)) _by_boss = true;
    if (_by_boss) pow_at(_dir, _from);
    invuln = 110;
    honey_t = 0;            // a hit knocks it out of the honey, too
    vx = _dir * 3.5;
    vy = -5;
    ball = false;
    boost_t = 0;
    tongue_t = 0;
    tongue_len = 0;
    obj_game.hurt_player(id);
    return true;
};

/// Hits boss _boss (with a boost or a stomp): 1 health, unless it turns the hit away. Returns
/// true if the hit counted. If it didn't (the boss is in its safe time after a hit, or armoured
/// against it) and the boss didn't hurt the snake instead (Big Cheese's bite), a dull thud and
/// a puff: the snake only bounced off. _stomp: it's a stomp (the boss's safe time is longer).
boss_strike = function(_boss, _stomp = false)
{
    var _g = obj_game;
    var _was_invuln = invuln;
    _boss.hit_landed = false;
    _boss.stomp_blow = _stomp;
    _boss.strike_blow = true;
    with (_boss) kill(1, other.id);
    if (instance_exists(_boss)) { _boss.stomp_blow = false; _boss.strike_blow = false; }
    if (!instance_exists(_boss) || _boss.hit_landed) return true;     // (gone: that was its last hit)
    if (invuln <= _was_invuln)
    {
        _g.play_sfx(_g.sfx.rebound);
        _g.burst(x + sign(_boss.x - x) * hw, y - 4, make_colour_rgb(200, 200, 210), 5);
    }
    return false;
};

/// Boosted into boss _boss: it takes the hit (see boss_strike). It's too big to boost through:
/// the ball bounces off it and the boost ends, and the boss's body can't hurt the snake for a
/// moment while it bounces clear. But spiky, charged or rolling (spiky_back), the boss hurts
/// the snake instead, as a snail's spikes do (blinking, it just bounces off with a thud).
/// Returns true if the snake was hurt.
boost_into_boss = function(_boss)
{
    if (_boss.spiky_back())
    {
        boost_t = 0;
        boost_cd = 20;
        if (take_hit(sign(x - _boss.x), _boss)) return true;
        obj_game.play_sfx(obj_game.sfx.rebound);
        obj_game.burst(x + sign(_boss.x - x) * hw, y - 4, make_colour_rgb(200, 200, 210), 5);
    }
    else boss_strike(_boss);
    if (!instance_exists(_boss)) return false;
    boss_safe = _boss;
    boss_safe_t = 45;
    vx = sign(x - _boss.x) * 5;
    vy = -5;
    boost_t = 0;
    boost_cd = 20;
    return false;
};

/// Pops up the red star of a boss's blow where it landed: the edge of the snake facing what
/// hit it (_from, as for take_hit), or, with nothing given, the side the blow came from. It
/// stays on that spot of the snake while the snake flies back.
pow_at = function(_dir, _from = noone)
{
    var _px = x - _dir * hw;
    var _py = y - 4;
    var _sx = undefined, _sy = undefined;
    if (is_array(_from)) { _sx = _from[0]; _sy = _from[1]; }
    else if (_from != noone && instance_exists(_from)) { _sx = _from.x; _sy = _from.y; }
    if (!is_undefined(_sx))
    {
        _px = clamp(_sx, x - hw, x + hw);
        _py = clamp(_sy, y - hh, y + hh);
    }
    pow_dx = _px - x;
    pow_dy = _py - y;
    pow_t = pow_time;
    pow_angle = random(360);
    pow_spikes = [];
    repeat (10) array_push(pow_spikes, random_range(0.75, 1.15));
};

/// Bounces up off a creature's head with speed _v: always the full bounce (letting go of Jump
/// doesn't cut it short), a bit higher while Jump is held. Off a boss (_boss) it doesn't pop
/// straight up: it carries on the way it was going (steer back and it lands on the boss
/// again). The boss can't touch it while it bounces clear.
stomp_bounce = function(_v, _boss = noone)
{
    vy = -(_v + (jump_held ? 1.2 : 0));
    sprung = true;
    if (_boss == noone) return;
    var _d = (abs(vx) > 0.3) ? sign(vx) : facing;
    vx = _d * max(abs(vx), 2.6);
    boss_safe = _boss;
    boss_safe_t = max(boss_safe_t, 20);
};

/// Hit by a chunk of honey: stuck where it lands for a while (no heart lost). A flung ball or
/// arrow flies through it.
honey_stick = function()
{
    if (snug == "fired" || sling == "flying" || honey_cd > 0 || parry_safe_t > 0) return;
    var _g = obj_game;
    if (sling != "") sling_end();
    if (snug != "") snug_end();
    if (honey_t == 0 && !variable_global_exists("honey_told")) { global.honey_told = true; _g.say("STUCK IN HONEY! PRESS JUMP TO WRIGGLE FREE", 150, stats); }
    honey_t = 120;
    ball = false;
    boost_t = 0;
    tongue_t = 0;
    tongue_len = 0;
    vx = 0;
    _g.play_sfx(_g.sfx.slurp);
    _g.burst(x, y - 4, make_colour_rgb(255, 190, 40), 10);
};

/// Breaks the cracked block at tile (_tx, _ty) (see obj_game.smash_tile). Online, the
/// joiner tells the host, which tells nobody else: the host's own smashes go the other way.
smash = function(_tx, _ty)
{
    var _g = obj_game;
    if (grid_type(_tx, _ty) != T_CRACK && grid_type(_tx, _ty) != T_SPEED) return;
    _g.smash_tile(_tx, _ty, stats);
    if (_g.net_mode == "client") _g.net_event({ t: "smash", x: _tx, y: _ty });
};

/// Remembers where it stands now, if that is a safe spot (on the ground or in water, off spikes).
note_safe_spot = function()
{
    if (!hidden && (on_ground || water_at(x, y)) && !touching_spikes() && !mud_at(x, y + hh - 2) && y < obj_game.lvl_h * TILE)
    {
        safe_x = x;
        safe_y = y;
    }
};

/// Online: the other PC's snake glides to where that PC last said it was.
mirror_step = function()
{
    note_safe_spot();
    // SNUG-ATTACK: a caught ball sits in this PC's own Sockee's C, not where the other PC
    // last saw it (that would trail behind).
    if (snug == "caught")
    {
        var _mate = snug_partner();
        if (instance_exists(_mate)) { snug_hold_ball(_mate); return; }
    }
    // THE SLINGSHOT: likewise, a sitting arrow sits in this PC's own Peto's string.
    if (sling == "nocked")
    {
        var _bow = snug_partner();
        if (instance_exists(_bow)) { sling_place(_bow); return; }
    }
    if (point_distance(x, y, net_tx, net_ty) > 160) { x = net_tx; y = net_ty; reset_body(); }
    else { x = lerp(x, net_tx, 0.45); y = lerp(y, net_ty, 0.45); }
    update_body();
};
