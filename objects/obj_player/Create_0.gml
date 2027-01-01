/// The snake hero: runs, jumps, glides with a spinning tail, lashes its tongue and
/// curls into a ball. Its body trails along the path the head has taken.

hw = 10;                // collision box half-width
was_mud = false;        // the swamps: in sticky mud last step
mud_free = 0;           // steps left that the mud lets go (just spat out of it)
dash_mud = false;       // the red dash started in mud: it lifts the snake up and out
wriggle_cd = 0;         // steps until it can wriggle in the mud again
hh = 12;                // collision box half-height
vx = 0;
vy = 0;
facing = 1;
on_ground = false;
hit_wall = 0;
hit_ceiling = false;
drop_through = false;
coyote = 0;             // frames left to jump after running off a ledge
jump_buffer = 0;        // frames a jump press is remembered before landing
copter = false;         // tail-spin glide (green snake)
copter_arm = false;     // Jump was pressed again in the air: the glide may start
// pid (0 or 1) is set by instance_create_layer before this runs.
stats = obj_game.pl[pid];   // this snake's score, lives, hearts, misses and checkpoint
skin = stats.skin;          // sprites and power of this snake
if (!variable_instance_exists(id, "remote")) remote = false;   // online: the other PC's snake
hidden = false;             // online joiner: fell in a pit, waiting for the host's "come back"
net_tx = x;                 // remote snake: where the other PC last said it was
net_ty = y;
safe_x = x;                 // the last safe spot it stood (or swam): out of lives, its
safe_y = y;                 // Snake Egg goes here (see obj_box_egg)
air_jump_ready = false; // red snake: the second jump is still available in this jump
boost_t = 0;            // frames left in a boost (C); only a boost hurts creatures
boost_cd = 0;           // short wait after a boost before the next one
boost_ready = true;     // one boost per jump, refilled on landing
hop_t = 0;              // steps left in which a swipe can still turn a jump from the ground into the rocket (touch controls)
hop_y = 0;              // ... and where that jump began
boost_dir = 1;          // red dash direction
boost_speed = 9;        // red dash speed (pixels per frame)
sprung = false;         // rising from a spring: letting go of jump must not cut it short
invuln = 0;
// Hit by a boss: a red comic star pops up where the blow landed and goes along with the
// snake as it's knocked back, then fades (take_hit sets it, pow_draw draws it, behind the snake).
// pow_spikes holds each spike's length, so every star is jagged in its own way.
pow_time = 18;          // how long a star lasts
pow_t = 0;
pow_dx = 0;             // where it is, from the snake's x, y
pow_dy = 0;
pow_angle = 0;
pow_spikes = [];
ball = false;
ball_angle = 0;
ball_slow = 0;
tongue_t = 0;           // 0 = tongue in; counts up while it lashes out and back
tongue_len = 0;
blink = 0;
gulp_t = 0;             // counts down while a swallowed egg travels down the body
was_swim = false;       // in water last step (for the splash)
inked = 0;              // hit by an octopus's ink: its screen is blotted for a while
boss_safe = noone;      // just boosted, flung or bounced off this boss: it can't hurt the snake...
boss_safe_t = 0;        // ...for this many more frames, while it bounces clear
jump_held = false;      // Jump held this step (a stomp bounces a bit higher)
honey_t = 0;            // stuck in honey (the monkey's): frames left
bitten_t = 0;           // Big Cheese bit its tail: no red dash for this many frames
firehat = false;        // hatched from a scorched egg: it wears a firefighter's helmet...
smoke_t = 0;            // ...and smokes for this many frames
honey_cd = 0;           // just wriggled free: honey can't stick again for a moment
talk = "";              // something the snake says, in a bubble over its head ("THE PATH IS BLOCKED!")
talk_t = 0;             // frames the bubble still shows
image_speed = 0;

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
parry_t = 0;            // frames since Parry was pressed (0: not parrying); the shield is up after PARRY_WIND
parry_blocked = false;  // the shield has blocked something in this parry
parry_safe_t = 0;       // frames of safe time left after the shield dropped
parry_air_used = false; // parried in the air: no more parries, glides or double jumps till it lands
parry_count = 0;        // parries so far (tells one parry's reflected projectiles from the next's)
parry_cd = 0;           // frames until it can parry again
parry_ting_t = 0;       // frames until a block rings and sparks again
parry_flash = 0;        // frames the shield still glows from a block

#macro PARRY_RADIUS 24  // how far from the head the tail shield curls

/// The degrees the tail shield covers, centred on the way the snake faces: as far round as
/// the tail reaches (each piece of body is seg_gap long), all the way round when it's long enough.
parry_arc = function()
{
    return min(360, radtodeg(body_len * seg_gap / PARRY_RADIUS));
};

/// True while the tail shield is up (past the wind-up).
parry_up = function() { return parry_t > PARRY_WIND; };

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

/// Where the tail lies while it's a shield: piece _i (0 = the neck) on the arc round the head.
parry_seg_pos = function(_i)
{
    var _arc = parry_arc();
    var _front = (facing > 0) ? 0 : 180;
    // The neck starts at the bottom end of the arc and the tail ends at the top end, the arc
    // centred on the front (a full circle starts behind the head).
    var _n = body_shown();
    var _step = _arc / max(1, _n - 1);
    if (_arc >= 360) _step = 360 / _n;
    var _a = _front - facing * (_arc / 2 - _step * _i);
    if (_arc >= 360) _a = _front + 180 - facing * _step * (_i + 0.5);
    return [x + lengthdir_x(PARRY_RADIUS, _a), y - 4 + lengthdir_y(PARRY_RADIUS, _a)];
};

/// The shield's glow along the tail (brighter just after a block).
parry_draw_glow = function()
{
    if (parry_safe_t > 0)
    {
        // The safe time after a block: a faint ring that flickers.
        if ((obj_game.frame div 3) mod 2 == 0) return;
        draw_set_colour(make_colour_rgb(170, 230, 255));
        draw_set_alpha(0.45);
        draw_circle(x, y - 4, PARRY_RADIUS + 4, true);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        return;
    }
    if (!parry_up()) return;
    var _g = obj_game;
    var _arc = parry_arc();
    var _front = (facing > 0) ? 0 : 180;
    var _a1 = (_arc >= 360) ? 0 : _front - _arc / 2;
    var _a2 = (_arc >= 360) ? 360 : _front + _arc / 2;
    draw_set_colour((parry_flash > 0) ? c_white : make_colour_rgb(170, 230, 255));
    draw_set_alpha((parry_flash > 0) ? 0.9 : 0.55);
    var _r = PARRY_RADIUS + 9;
    for (var _a = _a1; _a < _a2; _a += 10)
    {
        var _b = min(_a + 10, _a2);
        draw_line_width(x + lengthdir_x(_r, _a), y - 4 + lengthdir_y(_r, _a), x + lengthdir_x(_r, _b), y - 4 + lengthdir_y(_r, _b), 2);
    }
    draw_set_alpha(1);
    draw_set_colour(c_white);
};

// ---------- SNUG-ATTACK (two players): Sockee catches, Peto is the ball ----------
// See scr_snug.
snug = "";              // "" | call | snug | hold | fling (Sockee) | caught | fired (Peto)
snug_t = 0;             // frames in the current state
snug_push = 1;          // the way Peto's ball was rolling when Sockee caught it (-1 or 1)
snug_hold = -1;         // Sockee: frames Roll + Tongue have been held (-1: not counting)
snug_call = 0;          // Sockee: frames the "SNUG!" call still shows
snug_cd = 0;            // a short wait after the move before the next one

// ---------- THE SLINGSHOT (two players): Peto is the bow, Sockee the arrow ----------
// See scr_sling.
sling = "";             // "" | call | bow | loose (Peto) | nocked | flying (Sockee)
sling_t = 0;            // frames in the current state
sling_hold = -1;        // Peto: frames Roll + Tongue have been held (-1: not counting)
sling_call = 0;         // Peto: frames the "SLING!" call still shows
sling_elev = 30;        // Peto: the aim, degrees above flat
sling_side = 1;         // Peto: the side the bow shoots to (at first back towards Sockee), -1 or 1
sling_draw = 0;         // Peto: frames drawn since Sockee sat in the string
sling_level = 1;        // the strength, 1 to 3 (Peto's when he lets go; Sockee's in flight)
sling_dir = 0;          // Sockee as the arrow: the way it points, degrees
sling_cd = 0;           // a short wait after the move before the next one

// Movement tuning (pixels per frame at 60 frames a second).
run_accel = 0.35;
run_max = 3.3;
ball_max = 6.2;
gravity_pull = 0.45;
jump_speed = 11.4;      // rises ~138 px: clears 4 tiles (128 px) with room to spare
fall_max = 9;

// The body is a little rope: each segment keeps a set distance from the one in front,
// falls with gravity and rests on the ground, so it trails, drapes and dangles naturally.
// body_len grows with every right letter (the tail shield reaches further round with it), but the
// snake never looks longer than BODY_MAX pieces: a long word would make it far too big.
body_len = 5;
seg_gap = 11;
segs = [];
body_shown = function() { return min(body_len, BODY_MAX); };

reset_body = function()
{
    segs = [];
    for (var _i = 1; _i <= 14; _i++) array_push(segs, [x - facing * _i * seg_gap, y + 4]);
};
reset_body();

update_body = function()
{
    var _n = body_shown();
    // Parrying: the tail lies curled round the head as a shield (afterwards it trails off again
    // from there, like a rope).
    // (In the wind-up it swings round, reaching its place just as the shield goes up.)
    if (parry_t > 0)
    {
        var _k = parry_up() ? 1 : 1 / max(1, PARRY_WIND + 1 - parry_t);
        for (var _i = 0; _i < _n; _i++)
        {
            var _sp = parry_seg_pos(_i);
            var _s = segs[_i];
            _s[@ 0] = lerp(_s[0], _sp[0], _k);
            _s[@ 1] = lerp(_s[1], _sp[1], _k);
        }
        return;
    }
    var _px = x - facing * 9;
    var _py = y + 5;
    for (var _i = 0; _i < _n; _i++)
    {
        var _s = segs[_i];
        var _r = (_i == _n - 1) ? 5 : 8;
        _s[@ 1] += copter && _i == _n - 1 ? 0.5 : 2.2;
        // Rest on solid ground (and on logs, from above).
        var _t = tile_at(_s[0], _s[1] + _r);
        if (is_blocking(_t) || (_t == T_ONEWAY && _s[1] + _r - 3 < floor((_s[1] + _r) / TILE) * TILE + 4))
        {
            _s[@ 1] = floor((_s[1] + _r) / TILE) * TILE - _r;
        }
        // Keep the set distance from the segment in front.
        var _dx = _s[0] - _px;
        var _dy = _s[1] - _py;
        var _d = point_distance(0, 0, _dx, _dy);
        if (_d > seg_gap)
        {
            _s[@ 0] = _px + _dx / _d * seg_gap;
            _s[@ 1] = _py + _dy / _d * seg_gap;
        }
        _px = _s[0];
        _py = _s[1];
    }
};

mouth_x = function() { return x + facing * 17; };
mouth_y = function() { return y + 6; };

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

/// Draws the red comic star of a boss's blow (see pow_at), just behind the snake (its Draw
/// event draws it first, even while the snake blinks): it's there at once, big, on the spot of
/// the snake that was hit (it goes along as the snake is knocked back), settles, then fades.
pow_draw = function()
{
    if (pow_t <= 0 || hidden) return;
    var _age = pow_time - pow_t;
    var _scale = (_age < 5) ? lerp(1.3, 1, _age / 5) : 1;
    var _alpha = min(1, pow_t / 6);
    var _px = x + pow_dx;
    var _py = y + pow_dy;
    var _r = 20 * _scale;
    var _n = array_length(pow_spikes);

    // Three layers of the same jagged star: a yellow burst, the red star, a white-hot middle.
    var _layers = [
        [1.3, 0.62, make_colour_rgb(255, 220, 60)],
        [1.0, 0.5, make_colour_rgb(230, 30, 30)],
        [0.38, 0.5, make_colour_rgb(255, 245, 200)],
    ];
    for (var _l = 0; _l < array_length(_layers); _l++)
    {
        var _out = _r * _layers[_l][0];
        var _in = _out * _layers[_l][1];
        var _col = _layers[_l][2];
        draw_primitive_begin(pr_trianglefan);
        draw_vertex_colour(_px, _py, _col, _alpha);
        for (var _i = 0; _i <= _n * 2; _i++)
        {
            var _k = _i mod (_n * 2);
            var _len = (_k mod 2 == 0) ? _out * pow_spikes[_k div 2] : _in;
            var _a = pow_angle + _k * 180 / _n;
            draw_vertex_colour(_px + lengthdir_x(_len, _a), _py + lengthdir_y(_len, _a), _col, _alpha);
        }
        draw_primitive_end();
    }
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
