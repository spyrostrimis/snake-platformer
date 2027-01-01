/// Moves, jumps (green: jump again in the air to tail-spin, red: jump again in the air), lashes the
/// tongue, rolls, boosts (green rockets up, red dashes ahead) and drops through logs.
/// The keys depend on the player: see read_controls() in scr_util.

var _g = obj_game;
// Out of a scorched egg: it smokes for a while (on every PC).
if (smoke_t > 0)
{
    smoke_t--;
    if (smoke_t mod 4 == 0) part_particles_create(_g.ps, x + random_range(-8, 8), y - 10, _g.pt_smoke, 1);
}
// The red star of a boss's blow fades (see take_hit and pow_draw).
if (pow_t > 0) pow_t--;
// Online: the other PC's snake only follows what that PC reports.
if (remote) { mirror_step(); exit; }
if (_g.state != "play") exit;
if (hidden) exit;
// Online, while its player writes a developer note, this snake waits, frozen and safe.
if (note_hold_snake(id)) exit;

// Online, each PC plays one snake with the one-player keys (or any gamepad).
var _in = read_controls(pid, (_g.net_mode != "") ? 1 : _g.players_n);
// Stuck in honey: the snake can't move, jump or attack; pressing Jump (or Tongue, or Boost)
// wriggles it free sooner.
if (honey_cd > 0) honey_cd--;
if (honey_t > 0)
{
    honey_t -= (_in.jump_pressed || _in.tongue || _in.boost) ? 14 : 1;
    if (honey_t <= 0) { honey_t = 0; honey_cd = 120; _g.play_sfx(_g.sfx.pop); _g.burst(x, y - 4, make_colour_rgb(255, 190, 40), 8); }
    _in = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
    if (on_ground) vx = 0;
}

// ---------- Parry (Left Ctrl): the tail swings round, then the shield is up ----------
// (It cuts a tongue lash or a boost short: the parry wins.)
if (parry_cd > 0) parry_cd--;
if (parry_ting_t > 0) parry_ting_t--;
if (parry_flash > 0) parry_flash--;
if (parry_safe_t > 0) parry_safe_t--;
if (parry_t > 0)
{
    parry_t++;
    if (parry_t == PARRY_WIND + 1) _g.play_sfx(_g.sfx.guard);      // the shield is up
    if (parry_t > PARRY_WIND + PARRY_TIME)
    {
        // The shield drops. If it blocked anything, a moment's safe time to get clear.
        parry_t = 0;
        parry_cd = PARRY_CD;
        if (parry_blocked) parry_safe_t = PARRY_SAFE;
        parry_blocked = false;
    }
}
// One parry in the air, then none (and no glide or double jump) until it lands (or swims).
var _parry_grounded = on_ground || water_at(x, y);
if (_parry_grounded) parry_air_used = false;
if (_in.parry && parry_t == 0 && parry_cd == 0 && snug == "" && sling == "" && (_parry_grounded || !parry_air_used))
{
    parry_t = 1;
    parry_count++;
    if (!_parry_grounded) { parry_air_used = true; air_jump_ready = false; copter_arm = false; }
    tongue_t = 0;
    tongue_len = 0;
    if (boost_t > 0) { boost_t = 0; boost_cd = 20; }
    parry_blocked = false;
}
// Parrying (wind-up and shield), it holds still and can't attack: no moving, jumping, rolling, tongue or boost.
if (parry_t > 0)
{
    _in.left = false;
    _in.right = false;
    _in.down = false;
    _in.jump_pressed = false;
    _in.jump_held = false;
    _in.roll_held = false;
    _in.tongue = false;
    _in.tongue_held = false;
    _in.boost = false;
}
var _left  = _in.left;
var _right = _in.right;
var _down  = _in.down;
var _jump_pressed = _in.jump_pressed;
var _jump_held    = _in.jump_held;
jump_held = _jump_held;
var _tongue = _in.tongue;
var _roll_held = _in.roll_held;
var _boost_key = _in.boost;

if (invuln > 0) invuln--;
if (inked > 0) inked--;
if (gulp_t > 0) gulp_t--;
if (blink > 0) blink--; else if (irandom(180) == 0) blink = 8;
if (talk_t > 0) talk_t--;
if (boss_safe_t > 0) boss_safe_t--;
if (bitten_t > 0) bitten_t--;

// Christmas: on the sleigh, at a snowball cannon, or waiting while the Great Bell rings (see scr_xmas;
// never in the normal game).
if (xmas_snake_step(_in))
{
    image_index = (invuln > 90) ? 3 : ((blink > 0) ? 1 : 0);
    exit;
}

// ---------- SNUG-ATTACK (two players): calling, snugging, caught or flung, it runs this step ----------
if (snug_step(_in))
{
    image_index = (invuln > 90) ? 3 : ((blink > 0) ? 1 : 0);
    exit;
}
// ---------- THE SLINGSHOT (two players): calling, the bow, or the arrow, it runs this step ----------
if (sling_step(_in))
{
    image_index = (invuln > 90) ? 3 : ((blink > 0) ? 1 : 0);
    exit;
}

// ---------- Mud (the swamps): it sucks the snake in ----------
// In mud the snake sinks slowly and can't jump (Jump only wriggles). A boost pulls it out: the
// green rocket fires straight up from it; the red dash lifts the snake gently as it goes, up
// the bank and onto dry land. Sunk right under, it's hurt and spat out towards the nearer bank.
if (mud_free > 0) mud_free--;
var _mud = mud_free == 0 && !hidden && mud_at(x, y + hh - 2);
if (wriggle_cd > 0) wriggle_cd--;
if (_mud)
{
    var _mtx = floor(x / TILE);
    var _mty = floor((y + hh - 2) / TILE);
    while (_mty > 0 && _g.mud[_mtx][_mty - 1]) _mty--;
    var _surface_y = _mty * TILE;
    if (!was_mud)
    {
        _g.play_sfx(_g.sfx.squelch);
        _g.burst(x, _surface_y + 2, make_colour_rgb(90, 70, 60), 10);
        if (!variable_global_exists("mud_told"))
        {
            global.mud_told = true;
            _g.say_here("STUCK IN THE MUD! " + touch_hint("BOOST (C)", "JUMP + SWIPE " + (skin.boost == "up" ? "UP" : "RIGHT")) + (skin.boost == "up" ? " TO ROCKET OUT" : " TO DASH OUT"), 170);
        }
    }
    if (y - hh > _surface_y + 2)
    {
        // Swallowed: hurt, and spat out towards the nearer bank.
        var _l = 0, _r = 0;
        while (_mtx - _l > 0 && _g.mud[_mtx - _l][_mty]) _l++;
        while (_mtx + _r < _g.lvl_w - 1 && _g.mud[_mtx + _r][_mty]) _r++;
        var _out = (_l <= _r) ? -1 : 1;
        take_hit(_out);
        vx = _out * 3.6;
        vy = -10.5;
        sprung = true;          // (a full launch: letting go of Jump doesn't cut it short)
        mud_free = 30;
        _mud = false;
        _g.burst(x, _surface_y, make_colour_rgb(90, 70, 60), 16);
        _g.play_sfx(_g.sfx.splash);
    }
}
was_mud = _mud;

// ---------- Roll (hold Shift) and boost (press C) ----------
// A roll is just fast travel: it can't hurt creatures and creatures hurt it.
// A boost is a short burst that knocks out anything it touches. One boost per jump.
// The green rocket only launches from the ground; the red dash also works in mid-air.
if (boost_cd > 0) boost_cd--;
if (on_ground && boost_t == 0) boost_ready = true;
// (On a phone the rocket is a swipe up from JUMP, so the snake has just left the ground. It gets as high as from there.)
if (hop_t > 0) hop_t--;
// (Under water the green rocket works anywhere: there's no ground to push off in the deep.)
if ((water_at(x, y) || _mud) && boost_t == 0 && boost_cd == 0) boost_ready = true;
// (Bitten by Big Cheese, the red dash won't go for a while: just a puff.)
if (_boost_key && bitten_t > 0 && skin.boost == "dash") { _boost_key = false; _g.burst(x - facing * 14, y, c_white, 3); }
if (_boost_key && tongue_t == 0 && boost_t == 0 && boost_cd == 0 && boost_ready && (skin.boost != "up" || on_ground || hop_t > 0 || water_at(x, y) || _mud))
{
    boost_ready = false;
    dash_mud = _mud && skin.boost != "up";
    if (skin.boost == "up")
    {
        // Straight up, higher than a jump (~170 px: 5 tiles), with no sideways movement.
        boost_t = 36;
        vx = 0;
        vy = (hop_t > 0 && !on_ground) ? -sqrt(max(16, sqr(12.4) - 2 * gravity_pull * max(0, hop_y - y))) : -12.4;
    }
    else
    {
        boost_t = 20;
        boost_dir = facing;
        vx = boost_dir * boost_speed;
        vy = 0;
    }
    _g.play_sfx(_g.sfx.spring);
    _g.burst(x, y, skin.colour, 10);
}
var _was_ball = ball;
ball = boost_t > 0 || (_roll_held && tongue_t == 0);
if (boost_t > 0)
{
    if (--boost_t == 0) boost_cd = 20;
    if (_g.frame mod 3 == 0) _g.burst(x, y, skin.colour, 2);
}
var _dashing = boost_t > 0 && skin.boost == "dash";
// (A dash out of mud lifts the snake until its feet are clear of it, over the lip of the bank.)
var _mud_lift = _dashing && dash_mud && mud_free == 0 && mud_at(x, y + hh + 6);

// ---------- Run ----------
var _dir = _right - _left;
var _max = _dashing ? boost_speed : (ball ? ball_max : run_max);
if (_mud && !_dashing) _max = 1.1;          // wading through mud
if (_dir != 0)
{
    vx += _dir * (ball ? 0.25 : run_accel) * (on_ground ? 1 : 0.7);
    if (tongue_t == 0) facing = _dir;
}
else if (on_ground)
{
    vx = ball ? vx * 0.985 : approach(vx, 0, 0.4);
}
vx = clamp(vx, -_max, _max);
if (_dashing) vx = boost_dir * boost_speed;
// The green rocket goes only straight up: no steering until it's over.
var _rocket = boost_t > 0 && skin.boost == "up";
if (_rocket) vx = 0;
if (ball) ball_angle -= vx * 4;

// ---------- Water: swimming at the surface ----------
// In water the snake is held up (it floats with its head out), swims a little slower and
// can jump out from the surface as if from the ground.
// In a deep-water level (lvl.swim "free") it swims anywhere instead: Jump (or Up) swims up,
// Down dives, and with neither it sinks slowly. Where that water has a surface (the flooded
// rooms of the shipwreck), pressing Jump at the surface still jumps out.
var _swim = water_at(x, y);
var _surface = _swim && !water_at(x, y - 14);
var _free = _swim && _g.lvl.swim == "free";
if (_swim)
{
    if (!_dashing && !ball)
    {
        vx = clamp(vx, -2.6, 2.6);
        if (_dir == 0) vx = approach(vx, 0, 0.12);
    }
    if (_surface) coyote = 6;
    air_jump_ready = !_free;
    copter_arm = false;
    if (!was_swim && vy > 2)
    {
        _g.burst(x, y - 4, make_colour_rgb(170, 230, 255), 12);
        _g.play_sfx(_g.sfx.splash);
    }
}
was_swim = _swim;

// ---------- Jump, coyote time, jump buffer, drop through logs ----------
if (on_ground) coyote = 6; else if (coyote > 0) coyote--;
if (_mud)
{
    // No jumping out of mud: Jump just wriggles.
    coyote = 0;
    // (A wriggle only slows the sinking a little: it doesn't get the snake out.)
    if (_jump_pressed && wriggle_cd == 0) { vy = -0.8; wriggle_cd = 20; _g.burst(x, y - 4, make_colour_rgb(110, 90, 70), 3); }
    _jump_pressed = false;
    jump_buffer = 0;
    air_jump_ready = false;
    copter_arm = false;
}
if (_jump_pressed) jump_buffer = 6; else if (jump_buffer > 0) jump_buffer--;
drop_through = false;
var _jumped = false;
if (jump_buffer > 0 && coyote > 0)
{
    if (_down && on_ground && row_oneway(y + hh + 2, x - hw + 1, x + hw - 1) && !row_blocked(y + hh + 2, x - hw + 1, x + hw - 1))
    {
        drop_through = true;
        y += 2;
    }
    else
    {
        vy = -jump_speed * (ball ? 1.08 : 1);
        _jumped = true;
        if (touch_on()) { hop_t = 18; hop_y = y; }
        _g.play_sfx(_g.sfx.jump);
        part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 4);
    }
    jump_buffer = 0;
    coyote = 0;
}
// Red snake: one extra jump in mid-air, refilled on landing.
else if (skin.double_jump && _jump_pressed && !on_ground && air_jump_ready)
{
    air_jump_ready = false;
    jump_buffer = 0;
    vy = -jump_speed * 0.85;
    _g.play_sfx(_g.sfx.jump);
    part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 6);
}
if (on_ground) air_jump_ready = true;
// Green snake: the helicopter needs a second press of Jump in the air (holding the jump
// that took off isn't enough); after that, holding Jump keeps it going.
if (on_ground) copter_arm = false;
else if (_jump_pressed && !_jumped && !skin.double_jump) copter_arm = true;
// (After a parry in the air: no glide, no double jump, till it lands.)
if (parry_air_used) { copter_arm = false; air_jump_ready = false; }
// Let go early for a shorter jump (but never cut a rocket boost or a spring launch short).
if (vy >= 0) sprung = false;
if (!_jump_held && vy < -3 && !sprung && !(boost_t > 0 && skin.boost == "up")) vy *= 0.6;

// ---------- Gravity and the tail-spin glide (green snake only) ----------
vy = min(vy + gravity_pull, fall_max);
// The red dash flies straight ahead, holding its height (out of mud it climbs gently).
if (_dashing) vy = _mud_lift ? -3.6 : 0;
// Mud: the snake sinks slowly.
if (_mud && boost_t == 0) vy = min(vy, 0.3);
if (_free && boost_t == 0)
{
    // Deep water: no gravity, the snake swims where it's steered.
    vy -= gravity_pull;
    if (_jumped && !_surface) vy = -4;                   // pushing off the sea floor
    else if (_jumped) {}                                 // at the surface: a full jump out of the water
    else vy = approach(vy, _jump_held ? -2.8 : (_down ? 2.8 : 0.35), 0.22);
}
else if (_free) { vy -= gravity_pull; vy = approach(vy, 0, 0.25); }   // a boost, slowed by the water
else if (_swim && !_jumped)
{
    vy -= gravity_pull;                                  // the water holds the snake up...
    if (!_surface) { if (vy > -3) vy = max(vy - 0.4, -3); }  // ...under: it floats up
    else if (vy > 0) vy *= 0.7;                          // at the surface it bobs to rest
    if (vy > 3) vy = lerp(vy, 3, 0.3);                   // diving in: the water slows the fall
}
// (Rolling too: the glide uncurls the ball.)
copter = !skin.double_jump && boost_t == 0 && !on_ground && !_swim && copter_arm && _jump_held && vy > 0;
if (copter) ball = false;
// (Only now, after the glide may have uncurled it: holding Roll while gliding would otherwise
// curl and uncurl it every step, and the roll sound would rattle on.)
if (ball != _was_ball) _g.play_sfx(_g.sfx.ball);
if (copter)
{
    vy = min(vy, 1.2);
    if (_g.frame mod 8 == 0) _g.play_sfx(_g.sfx.copter);
}

// ---------- A rolling ball smashes cracked blocks ----------
if (ball)
{
    var _ahead = x + sign(vx) * (hw + 6);
    for (var _yy = y - hh + 2; _yy <= y + hh - 2; _yy += 10)
    {
        if (abs(vx) > 2.5 && tile_at(_ahead, _yy) == T_CRACK) smash(floor(_ahead / TILE), floor(_yy / TILE));
    }
    if (vy > 2) for (var _xx = x - hw + 2; _xx <= x + hw - 2; _xx += 9) if (tile_at(_xx, y + hh + 4) == T_CRACK) smash(floor(_xx / TILE), floor((y + hh + 4) / TILE));
}

// ---------- Currents drag the snake along (sideways in a lake, up a spout, down a fall) ----------
var _cur = current_at(x, y);
var _own_vx = vx;
if (!is_undefined(_cur))
{
    vx += _cur.vx;
    if (_cur.vy != 0) vy = approach(vy, _cur.vy, 0.8);
}

// ---------- Parrying: it stops on the ground and hangs still in the air ----------
if (parry_t > 0)
{
    vx = 0;
    _own_vx = 0;
    vy = on_ground ? gravity_pull : 0;     // (on the ground, still pressed onto it)
    jump_buffer = 0;
}

// ---------- Move ----------
var _was_air = !on_ground;
var _fall_speed = vy;
entity_move();
// The drag isn't the snake's own speed: it keeps only its own (unless a wall stopped it).
if (!is_undefined(_cur) && hit_wall == 0) vx = _own_vx;
if (on_ground && _was_air && _fall_speed > 4) part_particles_create(_g.ps, x, y + hh, _g.pt_dust, 5);
if (ball && hit_wall != 0)
{
    vx = -hit_wall * 2;
    _g.play_sfx(_g.sfx.ball);
    // A dash ends when it hits a wall (but out of mud it keeps pushing up the bank).
    if (_dashing && !_mud_lift) { boost_t = 0; boost_cd = 20; }
}

// The level's bottom is a bottomless pit.
if (y > _g.lvl_h * TILE + 40)
{
    _g.player_died(id);
    exit;
}
if (touching_spikes() && invuln == 0)
{
    if (parry_t == 0) vy = -7;
    take_hit(-facing, [x, y + hh + 8]);     // (spikes come from below)
}
note_safe_spot();

// ---------- Tongue: lash out, hold, pull back ----------
if (_tongue && tongue_t == 0 && !ball)
{
    tongue_t = 1;
    _g.play_sfx(_g.sfx.tongue);
}
if (tongue_t > 0)
{
    tongue_t++;
    tongue_len = (tongue_t <= 7) ? tongue_t / 7 * 104 : (tongue_t <= 11 ? 104 : max(0, 104 - (tongue_t - 11) / 8 * 104));
    if (tongue_t > 19) { tongue_t = 0; tongue_len = 0; }
    var _mx = mouth_x();
    var _my = mouth_y();
    // The tongue stops at rock: a wall, a cracked block or a speed block. It can't reach (or
    // pull anything out from) behind a block that has to be broken first.
    for (var _d = 0; _d < tongue_len; _d += 4)
    {
        if (is_blocking(tile_at(_mx + facing * _d, _my))) { tongue_len = max(0, _d - 2); break; }
    }
    var _tip = _mx + facing * tongue_len;
    if (tongue_t <= 11)
    {
        // Anything the tongue touches: creatures are knocked out, items are pulled in.
        // (A boss counts wherever the tongue touches its body: see tongue_touches.)
        with (obj_enemy)
        {
            if (is_harmless()) continue;
            var _tongued_boss = object_is_ancestor(object_index, obj_boss);
            if (_tongued_boss ? !tongue_touches(_mx, _my, _tip) : point_segment_distance(x, y, _mx, _my, _tip, _my) >= hh + 4) continue;
            if (boost_only) clank();    // a skeleton: the tongue just clanks off its bones
            else if (spiky_now())
            {
                // Spikes out (a snail): they prick the tongue.
                if (other.invuln == 0) with (other) take_hit(sign(x - other.x), other.id);
            }
            else
            {
                if (_tongued_boss) tongue_hit = [_mx, _my, _tip];
                kill(1, other.id);
                if (_tongued_boss && instance_exists(id)) tongue_hit = undefined;
            }
        }
        with (obj_pickup) if (!grabbed && can_take() && point_segment_distance(x, y, _mx, _my, _tip, _my) < 16) { grabbed = true; grabber = other.id; _g.play_sfx(_g.sfx.slurp); }
        // The tongue swipes slapping ivy aside (it swings out of the way for a moment).
        with (obj_ivy) if (state != "swiped" && _my > y + 20 && _my < y + 150 && x > min(_mx, _tip) - 14 && x < max(_mx, _tip) + 14) swipe(other.facing);
        // The tongue snaps up Baron Clawbucks's banknotes out of the air. Nothing else a boss or a
        // creature throws: those only a tail shield (the parry) turns away.
        with (obj_hazard) if (sprite_index == spr_banknote && !lasts() && point_segment_distance(x, y, _mx, _my, _tip, _my) < 12)
        {
            _g.play_sfx(_g.sfx.slurp);
            _g.burst(x, y, c_white, 6);
            if (_g.net_mode == "client") { _g.net_gone[$ string(net_id)] = true; _g.net_event({ t: "hazard", i: net_id }); }
            instance_destroy();
        }
    }
}

// ---------- Creatures ----------
// A stomp is a landing on a creature's head: falling onto the top of it, even rolled up as a
// ball or gliding down on the tail-spin. It's worked out once, before any bounce, so landing
// on two creatures at once stomps them both.
var _stomping = boost_t == 0 && (vy > 1.5 || (copter && vy > 0));
var _bounce = 0;            // the bounce off this step's stomps (0: none)
var _bounce_boss = noone;   // the boss it bounced off, if any
var _hurt = false;          // hurt this step: the knock-back wins over any bounce
with (obj_enemy)
{
    // A little mole under the ground is only a mound: nothing happens.
    if (is_harmless() || abs(x - other.x) >= hw + other.hw || abs(y - other.y) >= hh + other.hh) continue;
    // Only the top of it is its head: the snake's feet no more than a little way into it
    // (falling against the side of a big boss isn't a stomp).
    var _on_top = _stomping && other.y + other.hh - (y - hh) < min(hh + 8, 24);
    if (!object_is_ancestor(object_index, obj_boss))
    {
        if (other.boost_t > 0 && spiky_now())
        {
            // Boosting into spikes (a snail): the snake is hurt and bounces off.
            other.boost_t = 0;
            other.boost_cd = 20;
            if (other.invuln == 0) with (other) take_hit(sign(x - other.x), other.id);
            if (other.invuln > 0) _hurt = true;
        }
        else if (other.boost_t > 0) kill(1, other.id);     // a boost knocks it out
        else if (_on_top)
        {
            if (boost_only && !stomp_breaks)
            {
                // A skeleton: the snake bounces off its skull, and nobody gets hurt.
                clank();
                _bounce = max(_bounce, 8);
            }
            else if (spiky_now())
            {
                // Spikes out (a snail): landing on them hurts (blinking, it just bounces off).
                if (other.invuln == 0) { with (other) take_hit(sign(x - other.x), other.id); _hurt = true; }
                else _bounce = max(_bounce, 8);
            }
            else
            {
                // A stomp. A creature has no safe time between hits: one that takes a few
                // (hits > 1) can be bounced on again and again until it's out.
                kill(1, other.id);
                _bounce = max(_bounce, 7);
            }
        }
        else if (other.invuln == 0 && !gentle()) { with (other) take_hit(sign(x - other.x), other.id); _hurt = true; }
        continue;
    }

    // A boss. After each hit it has a safe time (hurt_t, its own length): nothing hurts it. For
    // the first moments of it (just_hit) touching it doesn't hurt a snake either, unless it's
    // doing a special move (an attack or its wind-up: is_attacking()); after that it does again.
    var _guarded = other.boss_safe == id && other.boss_safe_t > 0;
    if (other.boost_t > 0)
    {
        // A boost hits it (1 health; SNUG-ATTACK takes a third of its bar), and the ball
        // bounces off it; spiky, charged or rolling, it hurts the snake: see boost_into_boss.
        if (other.boost_into_boss(id)) _hurt = true;
    }
    else if (_on_top)
    {
        // Landing on it always bounces the snake off. In its safe time the hit doesn't count:
        // a dull thud (see boss_strike).
        if (spiky_back())
        {
            // Spiky or charged on top: landing on it hurts (blinking, the snake bounces off).
            if (other.invuln == 0) { with (other) take_hit(sign(x - other.x), other.id); _hurt = true; continue; }
        }
        else if (boost_only && !stomp_breaks) clank();     // Rex Bonejaw: stomps clank off his bones
        else other.boss_strike(id, true);     // a stomp: 1 health (some bosses turn it away: it clanks or fizzles, and thuds)
        _bounce = max(_bounce, 10);
        _bounce_boss = id;
    }
    // Touching it: it hurts, unless it was hit a moment ago and isn't doing a special move, or
    // this snake is bouncing clear of it.
    else if (other.invuln == 0 && !_guarded && !touch_safe(other.id) && (!just_hit() || is_attacking()))
    {
        with (other) take_hit(sign(x - other.x), other.id);
        _hurt = true;
    }
}
if (_bounce > 0 && !_hurt) stomp_bounce(_bounce, _bounce_boss);

// ---------- Items, springs, the checkpoint and the door ----------
with (obj_pickup) if (!grabbed && can_take() && abs(x - other.x) < PICKUP_X && abs(y - other.y) < PICKUP_Y) collect_now(other.id);
// A spring fires the moment the snake's feet touch its pad from above: landing on it,
// or simply walking onto it. The pad is 32 px wide, so anywhere over it counts.
with (obj_spring)
{
    // A spring perched up on a ledge: walk into it (or lash it) to kick it off the edge.
    if (perched)
    {
        var _kick = abs(x - other.x) < other.hw + 14 && abs((y - 14) - other.y) < other.hh + 14;
        if (!_kick && other.tongue_t > 0 && other.tongue_t <= 11) _kick = point_segment_distance(x, y - 14, other.mouth_x(), other.mouth_y(), other.mouth_x() + other.facing * other.tongue_len, other.mouth_y()) < 16;
        if (_kick) kick((x >= other.x) ? 1 : -1, true);
        continue;
    }
    if (falling) continue;
    var _feet = other.y + other.hh;
    if (other.vy >= 0 && abs(x - other.x) < 16 + other.hw - 2 && _feet >= y - 30 && _feet <= y + 1)
    {
        other.vy = -spring_power;  // 15: rises ~240 px, clears 7 tiles; a dropped big spring (19) ~400 px
        other.sprung = true;
        squash = 12;
        _g.play_sfx(_g.sfx.spring);
    }
}
// A beach umbrella throws the snake up nearly as high as a spring (from its top, 3 tiles up),
// then folds shut onto its owner's head for a while.
with (obj_umbrella)
{
    var _feet = other.y + other.hh;
    var _top = y - 96;
    if (fold_t == 0 && x == walk_to && other.vy >= 0 && abs(x - other.x) < 48 + other.hw - 4 && _feet >= _top - 4 && _feet <= _top + 16)
    {
        other.vy = -14;     // rises ~210 px above the umbrella
        other.sprung = true;
        fold();
        _g.play_sfx(_g.sfx.spring);
        _g.net_event({ t: "umb", i: net_id });
    }
}
with (obj_flag)
{
    // Each snake has its own checkpoint: the last flag it touched.
    // (Swimming freely in the deep, passing over or under it counts too, so it can't be missed.)
    var _deep = _g.lvl.swim == "free" && other.y > 2 * TILE && other.y < _g.lvl_h * TILE;
    if (!reached[other.pid] && abs(x - other.x) < 20 && (abs((y - 24) - other.y) < 30 || _deep))
    {
        reached[other.pid] = true;     // (it turns green in this snake's view only: see obj_flag's Draw)
        other.stats.checkpoint_x = x;
        other.stats.checkpoint_y = y - 12;
        _g.play_sfx(_g.sfx.flag);
        _g.say("CHECKPOINT!", 90, other.stats);
        if (_g.net_mode == "client") _g.net_event({ t: "flag", x: x, y: y - 12 });
    }
}
with (obj_door)
{
    if (abs(x - other.x) < 16 && abs((y - 30) - other.y) < 34)
    {
        if (open) _g.level_complete();
        else if (hint_cooldown == 0)
        {
            hint_cooldown = 150;
            var _todo = array_length(word_hidden_letters(_g.word, _g.guessed));
            _g.say("LOCKED! " + string(_todo) + " LETTER" + (_todo == 1 ? "" : "S") + " TO GO", 120, other.stats);
        }
    }
}

// ---------- The body follows like a rope ----------
update_body();

// ---------- Face ----------
if (invuln > 90) image_index = 3;
else if (tongue_t > 0) image_index = 2;
else if (blink > 0) image_index = 1;
else image_index = 0;
