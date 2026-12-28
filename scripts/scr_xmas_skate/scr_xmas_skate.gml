/// ROCKIN' AROUND THE HISS-MAS TREE: the ice-skating race of the HISS-MAS GAMES (see scr_xmas_games), for two snakes
/// on one PC, on one screen: rounds of the neighbourhood's ice rink at dusk, with the big tree in the middle and the
/// penguins in the stands.
///
/// The snakes skate by themselves, anticlockwise, and follow the rink. Left steers to the tree (the short way round),
/// Right to the outside; in the bends the ice carries them outwards. Down tucks (faster, but turns less), Jump hops.
///     Bump: steering into the other snake sends it sliding. Slid over the edge it lands in the snow, headfirst. Nobody
///         leaves the ice without a bump: at the edge a snake only scrapes along, which slows it.
///     Tongue: catches the snake in front and pulls it back, behind the one that holds Tongue, and drags it along. Both
///         are slower meanwhile. Jump dodges it, and tapping Jump tears loose.
///     Penguins throw presents on the ice (jump over them) and hot cocoa (a burst of speed).
///     The ice machine comes out for a round later on: a bump into it hurts, but the ice behind it is fast.
/// A snake close behind the other one is a bit faster (it's out of the wind), and so is one that is far behind.
///
/// The whole race is one struct, obj_game.xmas.skate (HissSkate), played while obj_game's state is "xskate". Like the
/// others, nothing of it is in a room. The rink lies flat: a place on it is (x, y), the tree at (0, 0), y growing
/// towards the players, and z is the height over the ice. at() makes that a point of the screen, in units of 960 x 540.
/// The picture spr_xmas_rink is drawn with the same numbers (rink_at in art_src/make_xmas_art.py): change both together.
#macro SKATE_W 960
#macro SKATE_H 540
#macro SKATE_S 160              // the rink's straights go from -this to this; a half circle at each end
#macro SKATE_IN 95              // the ice begins this far from the middle line (the island's edge)...
#macro SKATE_OUT 290            // ... and ends here
#macro SKATE_MID 190            // a round is measured here...
#macro SKATE_LAP (4 * SKATE_S + 2 * pi * SKATE_MID)     // ... and so long (about 1834; 20 is 1 m, so 92 m)
#macro SKATE_ROOM 13            // a snake gets this near to the edges
#macro SKATE_SIZE 1.15          // the snakes' size
#macro SKATE_BASE 4.3           // speed...
#macro SKATE_TUCK 5.0           // ... tucked...
#macro SKATE_BOOST 6.2          // ... and with cocoa
#macro SKATE_COCOA 100          // steps of it
#macro SKATE_FAST 1.13          // the ice behind the machine makes a snake faster by this...
#macro SKATE_DRAFT 1.06         // ... skating close behind the other one by this...
#macro SKATE_CHASE 0.08         // ... and being far behind by up to this much
#macro SKATE_TURN 2.1           // degrees a steering snake turns in a step...
#macro SKATE_FOLLOW 1.15        // ... and one that only follows the rink
#macro SKATE_ANGLE 48           // how far from the rink's way Left and Right steer
#macro SKATE_GRIP 0.085         // how fast the way it slides follows the way it looks
#macro SKATE_JUMP 3.5           // the jump...
#macro SKATE_FALL 0.17          // ... and the pull down
#macro SKATE_TOUCH 32           // two snakes this near bump...
#macro SKATE_HARD 0.9           // ... if they meet at least this fast (else they only push)
#macro SKATE_STUCK 80           // steps a snake is stuck in the snow...
#macro SKATE_TAP 8              // ... less so many for each tap of Jump
#macro SKATE_SAFE 80            // steps nothing can bump it afterwards
#macro SKATE_REACH 200          // how far the tongue gets...
#macro SKATE_LICK 11            // ... in so many steps
#macro SKATE_TOW 150            // steps it can hold the other snake at most
#macro SKATE_TEAR 7             // taps of Jump that tear loose
#macro SKATE_MACHINE 1.35       // the ice machine's speed

/// The rinks, from easy to hard. laps; presents: how many lie about at most; every: steps from one throw to the next;
/// machine: the round of the snake in front in which the ice machine comes out (0: never).
function xmas_skate_levels()
{
    static _all =
    [
        { name: "THE NEIGHBOURHOOD RINK", laps: 8, presents: 4, every: 170, machine: 4 },
    ];
    return _all;
}

/// Starts a race (obj_game), from its card or for another go.
function xmas_skate_start(_level = 0)
{
    with (obj_game)
    {
        xmas.skate = new HissSkate(character, _level);
        state = "xskate";
        xmas_games_music(1.1);
    }
}

function xmas_skate_again() { xmas_skate_start(obj_game.xmas.skate.level); }

function xmas_skate_free() { obj_game.xmas.skate = undefined; }

/// One step of the state "xskate" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_skate_step(_menu, _pause) { xmas_event_step(obj_game.xmas.skate, _menu, _pause, xmas_skate_again, xmas_skate_free); }

/// Draws the race over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_skate_draw() { obj_game.xmas.skate.draw(); }

/// A race. _first: player 1's snake (0 Peto, 1 Sockee); _level: which rink.
function HissSkate(_first, _level) : HissEvent() constructor
{
    level = _level;
    rules = xmas_skate_levels()[_level];
    end_t = 0;                  // steps since the first one got home
    time = 0;                   // steps it took
    behind = 0;                 // how far the other one still had to go
    last_lap = false;
    shake = 0;
    marks = [];                 // scratches in the ice, on the screen: { x1, y1, x2, y2, life }
    things = [];                // on the ice, or on their way there: { kind ("present", "cocoa"), x, y, fly (steps left), from (seat), age, look }
    throw_t = 200;              // steps until the next one is thrown
    machine = { on: false, done: false, p: 0, r: 420, x: 0, y: 0, ang: 0, far: 0, face: -1 };
    shine = [];                 // the smooth ice behind it: { x, y, ang, life }
    cheer = [0, 0];             // steps the fans of Peto and of Sockee are still beside themselves
    cards = { t: 0, seats: [0, 0, 0], text: ["10", "10", "10"] };       // the judges' cards, after a fall into the snow
    tree_seen = 1;              // the tree is pale while a snake is behind it
    seats = [];                 // the penguins: { x, y, s, who (their snake), odd }
    for (var _k = 3; _k >= 0; _k--)
    {
        for (var _i = 0; _i < 14 - (_k mod 2); _i++)
        {
            if (random(1) < 0.07) continue;
            array_push(seats, { x: 442 + (_k mod 2) * 17 + _i * 34.5 + random_range(-3, 3), y: 175 - _k * 23, s: 0.86 - _k * 0.04, who: irandom(1), odd: irandom(359) });
        }
    }
    snakes = [];
    var _in = irandom(1);       // who starts on the inside; the other one a bit ahead
    for (var _i = 0; _i < 2; _i++)
    {
        var _x = (_i == _in) ? -62 : -34, _y = (_i == _in) ? 150 : 222;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : 1 - _first,
            x: _x, y: _y, z: 0, vx: 0, vy: 0, vz: 0,
            h: 0,                                   // the way it looks: 0 right, 90 to the players, 180 left, 270 away
            pace: 0,                                // the speed it skates at
            p: SKATE_LAP + _x, dist: _x,            // where on the round it is, and how far it has got in all
            state: "skate",                         // skate | out (in the snow)
            tuck: false, steer: 0, face: 1, scrape: 0, draft: 0, fast: 0,
            knock_t: 0, flung: false,               // steps without control; by a bump, so that it can leave the ice
            spin: 0,                                // its head turns round while it slides
            safe_t: 0, boost_t: 0, buffer: 0, blink: 0,
            out_t: 0, side: 1, from_x: 0, from_y: 0, to_x: 0, to_y: 0,
            lick_t: 0, lick_a: 0, lick_cd: 0,       // the tongue: steps it is out, which way, steps until the next time
            tip_x: 0, tip_y: 0,
            tow_t: 0, tears: 0,                     // steps it has held the other one; how often that one tapped Jump
            falls: 0,                               // how often it landed in the snow
            segs: [], old_x: _x, old_y: _y,
            note: "", note_t: 0, note_col: c_white,
        };
        for (var _k = 1; _k <= 5; _k++) array_push(_p.segs, [_x - _k * 13, _y, 0]);
        array_push(snakes, _p);
    }

    static controls = function(_p) { return read_controls(_p.pid, 2); };

    static tell = function(_p, _text, _col = c_white, _time = 60) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    // ---------- The rink ----------

    /// Where the place (_x, _y, _z) is on the screen: [x, y, size].
    static at = function(_x, _y, _z = 0)
    {
        var _s = 1000 / (1131 - _y);
        return [480 + _x * _s, -225 + (600 - _z) * _s, _s];
    };

    /// Where on the round (_x, _y) is: { p: how far from the line (0 to SKATE_LAP), r: how far from the middle line,
    /// ang: which way the rink goes there }.
    static spot = function(_x, _y)
    {
        var _bend = pi * SKATE_MID;
        if (_x > SKATE_S)
        {
            var _a = darctan2(_x - SKATE_S, _y);
            return { p: SKATE_S + _a / 180 * _bend, r: point_distance(SKATE_S, 0, _x, _y), ang: -_a };
        }
        if (_x < -SKATE_S)
        {
            var _a = darctan2(-SKATE_S - _x, -_y);
            return { p: 3 * SKATE_S + _bend + _a / 180 * _bend, r: point_distance(-SKATE_S, 0, _x, _y), ang: -180 - _a };
        }
        if (_y < 0) return { p: 2 * SKATE_S + _bend - _x, r: -_y, ang: -180 };
        return { p: (_x < 0) ? SKATE_LAP + _x : _x, r: _y, ang: 0 };
    };

    /// The other way round: the place _p along the round and _r from the middle line: [x, y, ang].
    static place = function(_p, _r)
    {
        var _bend = pi * SKATE_MID;
        _p = ((_p mod SKATE_LAP) + SKATE_LAP) mod SKATE_LAP;
        if (_p < SKATE_S) return [_p, _r, 0];
        _p -= SKATE_S;
        if (_p < _bend) { var _a = _p / _bend * 180; return [SKATE_S + dsin(_a) * _r, dcos(_a) * _r, -_a]; }
        _p -= _bend;
        if (_p < 2 * SKATE_S) return [SKATE_S - _p, -_r, -180];
        _p -= 2 * SKATE_S;
        if (_p < _bend) { var _a = _p / _bend * 180; return [-SKATE_S - dsin(_a) * _r, -dcos(_a) * _r, -180 - _a]; }
        return [_p - _bend - SKATE_S, _r, 0];
    };

    /// The way from _from to _to along the round, the shorter way: ahead is more than 0.
    static ahead = function(_from, _to)
    {
        var _d = _to - _from;
        if (_d > SKATE_LAP / 2) _d -= SKATE_LAP;
        if (_d < -SKATE_LAP / 2) _d += SKATE_LAP;
        return _d;
    };

    /// Snow (or sparks) flies up at a place on the rink.
    static spray = function(_x, _y, _n, _col = c_white, _force = 2, _z = 0)
    {
        var _a = at(_x, _y, _z);
        puff(_a[0], _a[1], _n, _col, _force * _a[2]);
    };

    /// The player in front.
    static leader = function() { return (snakes[0].dist >= snakes[1].dist) ? 0 : 1; };

    static lap_of = function(_p) { return clamp(floor(_p.dist / SKATE_LAP) + 1, 1, rules.laps); };

    // ---------- Playing ----------

    static step = function()
    {
        t++;
        if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            if (t == 180)
            {
                phase = "go";
                t = 0;
                sound("flag");
                cheer = [90, 90];
                for (var _i = 0; _i < 2; _i++) { snakes[_i].pace = 1.6; tell(snakes[_i], "GO!", make_colour_rgb(160, 255, 140), 50); }
            }
        }
        if (shake > 0) shake--;
        if (cards.t > 0) cards.t--;
        for (var _i = 0; _i < 2; _i++) if (cheer[_i] > 0) cheer[_i]--;
        for (var _i = array_length(marks) - 1; _i >= 0; _i--) if (--marks[_i].life <= 0) array_delete(marks, _i, 1);
        for (var _i = array_length(shine) - 1; _i >= 0; _i--) if (--shine[_i].life <= 0) array_delete(shine, _i, 1);
        for (var _i = 0; _i < 2; _i++) move(snakes[_i]);
        if (phase == "go" && winner < 0)
        {
            meet();
            move_machine();
            move_things();
            check_laps();
        }
        else if (winner >= 0) { move_machine(); step_end(); }
        for (var _i = 0; _i < 2; _i++) body(snakes[_i]);
        // The tree goes pale in front of a snake.
        var _hidden = false;
        for (var _i = 0; _i < 2; _i++) if (snakes[_i].y < -40 && abs(snakes[_i].x) < 130) _hidden = true;
        if (machine.on && machine.y < -40 && abs(machine.x) < 130) _hidden = true;
        tree_seen = approach(tree_seen, _hidden ? 0.4 : 1, 0.06);
        move_bits();
    };

    /// One step of snake _p.
    static move = function(_p)
    {
        var _in = controls(_p);
        if (_p.note_t > 0) _p.note_t--;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;
        if (_p.safe_t > 0 && _p.state == "skate") _p.safe_t--;
        if (_p.lick_cd > 0) _p.lick_cd--;
        if (phase != "go") return;
        if (_p.state == "out") { move_out(_p, _in); return; }

        var _o = snakes[1 - _p.pid], _free = _p.knock_t <= 0 && winner < 0, _ground = _p.z <= 0;
        var _sp = spot(_p.x, _p.y), _held = _o.tow_t > 0;
        if (_p.knock_t > 0 && --_p.knock_t == 0) { _p.flung = false; _p.spin = 0; _p.pace = min(_p.pace, 2.4); }
        if (_p.boost_t > 0) _p.boost_t--;
        _p.steer = _free ? _in.right - _in.left : 0;
        _p.tuck = _free && _ground && _in.down;

        // How fast it wants to be.
        var _max = _p.tuck ? SKATE_TUCK : SKATE_BASE;
        if (_p.boost_t > 0) _max = SKATE_BOOST;
        _p.fast = _ground && on_shine(_p.x, _p.y);
        if (_p.fast) _max *= SKATE_FAST;
        var _gap = _o.dist - _p.dist, _far = point_distance(_p.x, _p.y, _o.x, _o.y);
        var _wind = _gap > 0 && _o.state == "skate" && _far < 170 && _far > 40 && abs(angle_difference(darctan2(_o.y - _p.y, _o.x - _p.x), _p.h)) < 24;
        _p.draft = clamp(_p.draft + (_wind ? 0.05 : -0.05), 0, 1);
        _max *= lerp(1, SKATE_DRAFT, _p.draft) * (1 + SKATE_CHASE * clamp((_gap - 150) / 750, 0, 1));
        if (_p.tow_t > 0) _max = SKATE_BASE * 0.8;
        if (_held) _max = SKATE_BASE * ((ahead(_o.p, _p.p) > -50) ? 0.25 : 0.8);
        if (winner >= 0) _max = 0;
        if (_free || winner >= 0) _p.pace = approach(_p.pace, _max, (_p.pace < _max) ? ((_p.boost_t > 0) ? 0.14 : 0.045) : (_held ? 0.12 : 0.03));

        // It turns the way the rink goes, or away from that as it steers; what it slides follows.
        if (_p.knock_t <= 0)
        {
            var _rate = ((_p.steer != 0) ? SKATE_TURN : SKATE_FOLLOW) * (_p.tuck ? 0.6 : 1) * (_ground ? 1 : 0.4) * (_held ? 0.6 : 1);
            _p.h += clamp(angle_difference(_sp.ang + _p.steer * SKATE_ANGLE, _p.h), -_rate, _rate);
            var _grip = _ground ? SKATE_GRIP : 0.012;
            _p.vx = lerp(_p.vx, dcos(_p.h) * _p.pace, _grip);
            _p.vy = lerp(_p.vy, dsin(_p.h) * _p.pace, _grip);
        }
        else
        {
            _p.vx *= 0.955;
            _p.vy *= 0.955;
            _p.spin += 17 * _p.face;
            if (_ground && t mod 2 == 0) spray(_p.x, _p.y, 1);
        }
        if (_held && ahead(_o.p, _p.p) <= -50) dragged(_p, _o);

        // Jumping.
        if (_free && _in.jump_pressed)
        {
            if (_held)
            {
                // (Held by a tongue it tears at it instead.)
                spray(_p.x, _p.y, 4, make_colour_rgb(255, 150, 180), 2, 10);
                sound("whip");
                if (++_o.tears >= SKATE_TEAR) { tell(_p, "FREE!", make_colour_rgb(160, 255, 140)); let_go(_o); sound("snap"); }
            }
            else _p.buffer = 6;
        }
        else if (_p.buffer > 0) _p.buffer--;
        if (_free && _p.buffer > 0 && _ground)
        {
            _p.vz = SKATE_JUMP;
            _p.buffer = 0;
            _ground = false;
            sound("jump");
            spray(_p.x, _p.y, 5);
        }
        if (!_ground || _p.vz > 0)
        {
            _p.z += _p.vz;
            _p.vz -= SKATE_FALL;
            if (_p.z <= 0) { _p.z = 0; _p.vz = 0; spray(_p.x, _p.y, 5); xmas_sfx("scrape"); }
        }
        _p.x += _p.vx;
        _p.y += _p.vy;
        edges(_p);
        if (abs(_p.vx) > 0.6) _p.face = sign(_p.vx);

        // How far it has got.
        var _now = spot(_p.x, _p.y).p;
        _p.dist += ahead(_p.p, _now);
        _p.p = _now;

        // Its skates scratch the ice, and throw it up in a sharp turn.
        if (t mod 5 == 0)
        {
            var _a = at(_p.old_x, _p.old_y), _b = at(_p.x, _p.y);
            if (_p.z <= 0 && array_length(marks) < 260) array_push(marks, { x1: _a[0], y1: _a[1] + 11 * _a[2], x2: _b[0], y2: _b[1] + 11 * _b[2], life: 520 });
            _p.old_x = _p.x;
            _p.old_y = _p.y;
            if (_p.z <= 0 && _p.steer != 0 && _p.pace > 3) spray(_p.x - dcos(_p.h) * 14, _p.y - dsin(_p.h) * 14, 1, make_colour_rgb(214, 236, 255), 1.6);
        }
        if (_p.boost_t > 0 && t mod 3 == 0) spray(_p.segs[4][0], _p.segs[4][1], 1, make_colour_rgb(255, 200, 110), 1.8);
        if (_p.fast && t mod 5 == 0) spray(_p.x, _p.y, 1, make_colour_rgb(190, 250, 255), 1.4);
        if (winner < 0) tongue(_p, _in, _free);
    };

    /// Snake _p at the edges of the ice: it scrapes along them, but a bump throws it over.
    static edges = function(_p)
    {
        var _sp = spot(_p.x, _p.y), _low = SKATE_IN + SKATE_ROOM, _high = SKATE_OUT - SKATE_ROOM;
        if (_p.scrape > 0) _p.scrape--;
        if (_sp.r >= _low && _sp.r <= _high) return;
        var _side = (_sp.r > _high) ? 1 : -1;
        var _nx = -dsin(_sp.ang), _ny = dcos(_sp.ang);          // (outwards)
        var _out = (_p.vx * _nx + _p.vy * _ny) * _side;
        if (_p.flung && _out > 1.2) { go_out(_p, _side); return; }
        var _q = place(_sp.p, (_side > 0) ? _high : _low);
        _p.x = _q[0];
        _p.y = _q[1];
        if (_out <= 0) return;
        _p.vx -= _nx * _out * _side;
        _p.vy -= _ny * _out * _side;
        if (_p.z > 0) return;
        _p.pace = max(2.2, _p.pace * 0.982);
        if (_p.scrape == 0) xmas_sfx("scrape");
        _p.scrape = 14;
        if (t mod 2 == 0) spray(_p.x + _nx * 12 * _side, _p.y + _ny * 12 * _side, 2);
    };

    // ---------- Bumping, and landing in the snow ----------

    /// The snakes bump into each other.
    static meet = function()
    {
        var _a = snakes[0], _b = snakes[1];
        if (_a.state != "skate" || _b.state != "skate" || abs(_a.z - _b.z) > 15) return;
        // Head to head, or one's head into the other one's back.
        var _d = point_distance(_a.x, _a.y, _b.x, _b.y);
        if (_d < SKATE_TOUCH) { bump(_a, _b, _b.x - _a.x, _b.y - _a.y, _d); return; }
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _o = snakes[1 - _i], _s = _o.segs[2];
            _d = point_distance(_p.x, _p.y, _s[0], _s[1]);
            if (_d < SKATE_TOUCH - 8) { bump(_p, _o, _s[0] - _p.x, _s[1] - _p.y, _d, true); return; }
        }
    };

    /// Snakes _a and _b touch, and from _a to _b it is (_dx, _dy), _d long. _back: only _a can be the one that hits.
    static bump = function(_a, _b, _dx, _dy, _d, _back = false)
    {
        if (_d < 0.1) { _dx = 0; _dy = 1; _d = 1; }
        _dx /= _d;
        _dy /= _d;
        // They don't go through each other. (On the tongue they do: one is pulled past the other.)
        if (_a.tow_t > 0 || _b.tow_t > 0) return;
        var _near = (SKATE_TOUCH - (_back ? 8 : 0) - _d) / 2;
        _a.x -= _dx * _near;
        _a.y -= _dy * _near;
        _b.x += _dx * _near;
        _b.y += _dy * _near;
        if (_a.safe_t > 0 || _b.safe_t > 0 || _a.knock_t > 0 || _b.knock_t > 0) return;
        var _pa = _a.vx * _dx + _a.vy * _dy, _pb = -(_b.vx * _dx + _b.vy * _dy), _hard = _pa + _pb;
        if (_hard < SKATE_HARD) return;
        // Whoever goes at the other one faster is the one that hits; the same, and both slide.
        shake = 8;
        sound("bonk");
        var _m = at((_a.x + _b.x) / 2, (_a.y + _b.y) / 2, 12);
        puff(_m[0], _m[1], 16, make_colour_rgb(255, 236, 150), 4);
        if (!_back && abs(_pa - _pb) < 0.45)
        {
            fling(_a, -_dx, -_dy, 2.4 + _hard, 26);
            fling(_b, _dx, _dy, 2.4 + _hard, 26);
            tell(_a, "CLASH!", make_colour_rgb(255, 230, 120), 45);
            return;
        }
        var _hit = (_back || _pa > _pb) ? _a : _b, _way = (_hit == _a) ? 1 : -1, _o = snakes[1 - _hit.pid];
        fling(_o, _dx * _way, _dy * _way, min(9, 3.6 + _hard * 1.5), 30 + _hard * 5);
        _hit.vx -= _dx * _way * _hard * 0.6;
        _hit.vy -= _dy * _way * _hard * 0.6;
        _hit.pace *= 0.92;
        _hit.safe_t = 20;
        cheer[_hit.who] = max(cheer[_hit.who], 50);
        tell(_hit, choose("BUMP!", "HIP CHECK!", "MOVE IT!"), make_colour_rgb(160, 255, 140), 45);
        tell(_o, choose("WHOA!", "HEY!", "WAAAH!"), make_colour_rgb(255, 170, 120), 45);
    };

    /// Snake _p slides away towards (_dx, _dy), without control, for _time steps. _flung: over the edge too.
    static fling = function(_p, _dx, _dy, _force, _time, _flung = true)
    {
        let_go(snakes[0]);
        let_go(snakes[1]);
        _p.vx = _p.vx * 0.55 + _dx * _force;
        _p.vy = _p.vy * 0.55 + _dy * _force;
        _p.knock_t = round(_time);
        _p.flung = _flung;
        _p.boost_t = 0;
        _p.lick_t = 0;
        _p.pace *= 0.6;
        _p.spin = 0;
    };

    /// Snake _p flies off the ice, to the outside (_side 1) or onto the island (-1), and into the snow.
    static go_out = function(_p, _side)
    {
        let_go(snakes[0]);
        let_go(snakes[1]);
        var _to = place(_p.p + 30, (_side > 0) ? SKATE_OUT + 30 : SKATE_IN - 36);
        _p.state = "out";
        _p.out_t = 0;
        _p.side = _side;
        _p.from_x = _p.x;
        _p.from_y = _p.y;
        _p.to_x = _to[0];
        _p.to_y = _to[1];
        _p.knock_t = 0;
        _p.flung = false;
        _p.boost_t = 0;
        _p.lick_t = 0;
        _p.falls++;
        sound("whip");
    };

    /// One step of a snake that is out: it flies into the snow, sticks in it, and hops back onto the ice.
    static move_out = function(_p, _in)
    {
        var _fly = 18, _hop = 20, _was = _p.out_t;
        _p.out_t++;
        if (_p.out_t <= _fly)
        {
            var _q = _p.out_t / _fly;
            _p.x = lerp(_p.from_x, _p.to_x, _q);
            _p.y = lerp(_p.from_y, _p.to_y, _q);
            _p.z = dsin(180 * _q) * 34;
            _p.spin += 22 * _p.face;
            if (_p.out_t < _fly) return;
            _p.z = 0;
            _p.spin = 0;
            shake = 10;
            sound("splash");
            sound("squelch");
            spray(_p.x, _p.y, 34, c_white, 4.4);
            tell(_p, "HEADFIRST!", make_colour_rgb(255, 170, 120), 70);
            // The other one's fans go wild, and the judges like it.
            var _who = snakes[1 - _p.pid].who, _n = array_length(seats);
            cheer[_who] = 130;
            cards.t = 130;
            for (var _k = 0; _k < 3; _k++) { cards.seats[_k] = _n - 11 + _k * 4; cards.text[_k] = choose("10", "10", "9.9", "9.5"); }
            xmas_sfx("jingle");
            return;
        }
        if (winner >= 0) return;            // (the race is over: it stays in there)
        if (_p.out_t < _fly + SKATE_STUCK)
        {
            if (_in.jump_pressed) { _p.out_t = min(_p.out_t + SKATE_TAP, _fly + SKATE_STUCK - 1); spray(_p.x, _p.y, 5, c_white, 2.4); sound("rattle"); }
            return;
        }
        if (_p.out_t >= _fly + SKATE_STUCK && _was < _fly + SKATE_STUCK)
        {
            var _to = place(_p.p + 36, (_p.side > 0) ? SKATE_OUT - 34 : SKATE_IN + 34);
            _p.from_x = _p.x;
            _p.from_y = _p.y;
            _p.to_x = _to[0];
            _p.to_y = _to[1];
            _p.h = _to[2];
            sound("pop");
            spray(_p.x, _p.y, 16, c_white, 3);
        }
        var _q = min(1, (_p.out_t - _fly - SKATE_STUCK) / _hop);
        _p.x = lerp(_p.from_x, _p.to_x, _q);
        _p.y = lerp(_p.from_y, _p.to_y, _q);
        _p.z = dsin(180 * _q) * 30;
        if (_q < 1) return;
        _p.z = 0;
        _p.vz = 0;
        _p.state = "skate";
        _p.safe_t = SKATE_SAFE;
        _p.pace = 2.6;
        _p.vx = dcos(_p.h) * 2.6;
        _p.vy = dsin(_p.h) * 2.6;
        _p.old_x = _p.x;
        _p.old_y = _p.y;
        var _now = spot(_p.x, _p.y).p;
        _p.dist += ahead(_p.p, _now);
        _p.p = _now;
    };

    // ---------- The tongue ----------

    static tongue = function(_p, _in, _free)
    {
        var _o = snakes[1 - _p.pid];
        if (_p.tow_t > 0)
        {
            _p.tow_t++;
            _p.tip_x = _o.x;
            _p.tip_y = _o.y;
            var _d = point_distance(_p.x, _p.y, _o.x, _o.y);
            if (t mod 6 == 0) spray(_o.x, _o.y, 2, make_colour_rgb(214, 236, 255), 1.8);
            if (!_free || _o.state != "skate" || _o.knock_t > 0 || _d > SKATE_REACH + 90 || (!_in.tongue_held && _p.tow_t > 10) || _p.tow_t > SKATE_TOW) let_go(_p);
            return;
        }
        if (_p.lick_t == 0)
        {
            if (!_in.tongue || !_free || _p.lick_cd > 0 || _o.tow_t > 0) return;
            // It aims by itself at the other snake, if that is about in front.
            _p.lick_t = 1;
            _p.lick_a = _p.h;
            var _to = darctan2(_o.y - _p.y, _o.x - _p.x);
            if (_o.state == "skate" && point_distance(_p.x, _p.y, _o.x, _o.y) < SKATE_REACH + 40 && abs(angle_difference(_to, _p.h)) < 55) _p.lick_a = _to;
            sound("tongue");
        }
        _p.lick_t++;
        var _far = SKATE_REACH * ((_p.lick_t <= SKATE_LICK) ? _p.lick_t / SKATE_LICK : max(0, 1 - (_p.lick_t - SKATE_LICK) / 7));
        _p.tip_x = _p.x + dcos(_p.lick_a) * _far;
        _p.tip_y = _p.y + dsin(_p.lick_a) * _far;
        if (_p.lick_t > SKATE_LICK + 7) { _p.lick_t = 0; _p.lick_cd = 70; return; }
        for (var _i = array_length(things) - 1; _i >= 0; _i--)
        {
            var _h = things[_i];
            if (_h.kind != "cocoa" || _h.fly > 0 || point_distance(_p.tip_x, _p.tip_y, _h.x, _h.y) > 30) continue;
            array_delete(things, _i, 1);
            drink(_p);
            _p.lick_t = max(_p.lick_t, SKATE_LICK);
        }
        if (_p.lick_t > SKATE_LICK || _o.state != "skate" || _o.safe_t > 0 || _o.z > 13) return;
        var _hit = point_distance(_p.tip_x, _p.tip_y, _o.x, _o.y) < 26;
        for (var _k = 0; _k < 5; _k += 2) if (point_distance(_p.tip_x, _p.tip_y, _o.segs[_k][0], _o.segs[_k][1]) < 22) _hit = true;
        if (!_hit) return;
        _p.lick_t = 0;
        _p.tow_t = 1;
        _p.tears = 0;
        _o.boost_t = 0;
        _o.lick_t = 0;
        sound("slurp");
        sound("squelch");
        cheer[_p.who] = max(cheer[_p.who], 60);
        tell(_p, "GOTCHA!", make_colour_rgb(255, 150, 190), 50);
        tell(_o, "MY TAIL!", make_colour_rgb(255, 170, 120), 50);
    };

    /// Snake _p lets the other one go (if it holds it).
    static let_go = function(_p)
    {
        if (_p.tow_t <= 0) return;
        _p.tow_t = 0;
        _p.lick_cd = 220;
        snakes[1 - _p.pid].safe_t = max(snakes[1 - _p.pid].safe_t, 20);
        sound("snap");
    };

    /// Snake _p hangs behind snake _o on its tongue, and swings from side to side as it steers.
    static dragged = function(_p, _o)
    {
        var _bx = _o.x - dcos(_o.h) * 74 - dsin(_o.h) * _p.steer * 46, _by = _o.y - dsin(_o.h) * 74 + dcos(_o.h) * _p.steer * 46;
        _p.vx = lerp(_p.vx, _o.vx + (_bx - _p.x) * 0.06, 0.2);
        _p.vy = lerp(_p.vy, _o.vy + (_by - _p.y) * 0.06, 0.2);
    };

    // ---------- Things on the ice, and the ice machine ----------

    static move_things = function()
    {
        // The penguins throw something: cocoa now and then, else a present.
        if (--throw_t <= 0)
        {
            throw_t = round(rules.every * random_range(0.7, 1.3));
            var _n = 0, _mugs = 0;
            for (var _i = 0; _i < array_length(things); _i++) if (things[_i].kind == "cocoa") _mugs++; else _n++;
            if (_mugs == 0 && irandom(2) == 0) toss("cocoa"); else if (_n < rules.presents) toss("present");
        }
        for (var _i = array_length(things) - 1; _i >= 0; _i--)
        {
            var _h = things[_i];
            if (_h.fly > 0)
            {
                if (--_h.fly == 0) { spray(_h.x, _h.y, 8); sound("rebound"); }
                continue;
            }
            _h.age++;
            if (_h.age > 1500) { spray(_h.x, _h.y, 8); array_delete(things, _i, 1); continue; }
            // Under the machine's wheels.
            if (machine.on && point_distance(_h.x, _h.y, machine.x, machine.y) < 50) { burst(_h); array_delete(things, _i, 1); continue; }
            for (var _k = 0; _k < 2; _k++)
            {
                var _p = snakes[_k];
                if (_p.state != "skate" || point_distance(_p.x, _p.y, _h.x, _h.y) > 25) continue;
                if (_h.kind == "cocoa") { if (_p.z > 28) continue; drink(_p); }
                else
                {
                    if (_p.z > 11) continue;
                    burst(_h);
                    if (_p.safe_t <= 0)
                    {
                        sound("bonk");
                        fling(_p, 0, 0, 0, 34, false);
                        _p.pace = 1.4;
                        tell(_p, choose("OOPS!", "UNWRAPPED!", "FRAGILE!"), make_colour_rgb(255, 170, 120), 50);
                    }
                }
                array_delete(things, _i, 1);
                break;
            }
        }
    };

    /// A penguin throws a _kind onto the ice, where there's room and nobody is about to be. (Cocoa: ahead of the last one.)
    static toss = function(_kind)
    {
        repeat (12)
        {
            var _last = snakes[1 - leader()];
            var _p = (_kind == "cocoa") ? _last.p + random_range(420, 900) : random(SKATE_LAP), _r = random_range(SKATE_IN + 34, SKATE_OUT - 34);
            var _to = place(_p, _r), _ok = true;
            _p = spot(_to[0], _to[1]).p;
            if (abs(ahead(_p, 0)) < 130) continue;          // (not on the line)
            for (var _i = 0; _i < 2; _i++) { var _far = ahead(snakes[_i].p, _p); if (_far > -60 && _far < 400) _ok = false; }
            for (var _i = 0; _i < array_length(things); _i++) if (point_distance(_to[0], _to[1], things[_i].x, things[_i].y) < 110) _ok = false;
            if (machine.on && point_distance(_to[0], _to[1], machine.x, machine.y) < 130) _ok = false;
            if (!_ok) continue;
            array_push(things, { kind: _kind, x: _to[0], y: _to[1], fly: 75, from: irandom(array_length(seats) - 1), age: 0, look: irandom(3) });
            sound("throw_");
            return;
        }
    };

    /// Present _h bursts into paper and ribbons.
    static burst = function(_h)
    {
        for (var _k = 0; _k < 4; _k++) spray(_h.x, _h.y, 7, make_colour_hsv(_k * 64 + 10, 190, 255), 3.4, 14);
        sound("smash");
    };

    static drink = function(_p)
    {
        _p.boost_t = SKATE_COCOA;
        xmas_sfx("got_gust");
        sound("gulp");
        tell(_p, "HOT COCOA!", make_colour_rgb(255, 200, 110), 60);
        spray(_p.x, _p.y, 14, make_colour_rgb(255, 200, 110), 2.6, 12);
    };

    /// True where the ice machine has just been.
    static on_shine = function(_x, _y)
    {
        for (var _i = 0; _i < array_length(shine); _i++) if (point_distance(_x, _y, shine[_i].x, shine[_i].y) < 32) return true;
        return false;
    };

    /// The ice machine comes in from the right, goes round once, and out again on the left.
    static move_machine = function()
    {
        var _m = machine;
        if (!_m.on)
        {
            if (_m.done || rules.machine == 0 || winner >= 0 || lap_of(snakes[leader()]) < rules.machine) return;
            _m.on = true;
            _m.p = SKATE_S + pi * SKATE_MID * 0.3;
            _m.r = 420;
            _m.far = 0;
            xmas_sfx("hoho");
        }
        _m.p += SKATE_MACHINE;
        _m.far += SKATE_MACHINE;
        var _leave = _m.far > SKATE_LAP * 1.35;
        _m.r = _leave ? _m.r + 1.1 : approach(_m.r, SKATE_MID + 5 + 52 * dsin(_m.far * 0.32), 1.1);
        var _q = place(_m.p, _m.r), _dx = _q[0] - _m.x;
        _m.x = _q[0];
        _m.y = _q[1];
        _m.ang = _q[2];
        if (abs(_dx) > 0.35 && abs(_dx) < 20) _m.face = sign(_dx);
        if (_leave && _m.r > 430) { _m.on = false; _m.done = true; return; }
        if (_m.r > SKATE_OUT + 10) return;
        if (t mod 9 == 0) array_push(shine, { x: _m.x - dcos(_m.ang) * 44, y: _m.y - dsin(_m.ang) * 44, ang: _m.ang, life: 840 });
        // It rubs out the scratches.
        var _a = at(_m.x, _m.y);
        for (var _i = array_length(marks) - 1; _i >= 0; _i--) if (point_distance(marks[_i].x2, marks[_i].y2, _a[0], _a[1]) < 32) array_delete(marks, _i, 1);
        if (winner >= 0) return;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i];
            if (_p.state != "skate" || _p.knock_t > 0 || _p.z > 40) continue;
            for (var _k = -1; _k <= 1; _k++)
            {
                var _cx = _m.x + dcos(_m.ang) * _k * 34, _cy = _m.y + dsin(_m.ang) * _k * 34, _d = point_distance(_cx, _cy, _p.x, _p.y);
                if (_d > 36) continue;
                _dx = (_p.x - _cx) / max(1, _d);
                var _dy = (_p.y - _cy) / max(1, _d);
                _p.x = _cx + _dx * 37;
                _p.y = _cy + _dy * 37;
                fling(_p, _dx, _dy, 3.4, 34, _p.safe_t <= 0);
                sound("clank");
                sound("bonk");
                shake = 8;
                spray(_p.x, _p.y, 14, make_colour_rgb(255, 236, 150), 3, 10);
                tell(_p, "HONK HONK!", make_colour_rgb(255, 170, 120), 50);
                break;
            }
        }
    };

    // ---------- Rounds, and the end ----------

    static check_laps = function()
    {
        var _a = snakes[0], _b = snakes[1], _goal = rules.laps * SKATE_LAP;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _lap = floor(_p.dist / SKATE_LAP);
            if (_lap <= (_p[$ "laps"] ?? 0) || _lap >= rules.laps) continue;
            _p.laps = _lap;
            sound("gem");
            cheer[_p.who] = max(cheer[_p.who], 40);
            if (_lap == rules.laps - 1)
            {
                tell(_p, "LAST LAP!", make_colour_rgb(255, 230, 120), 90);
                if (!last_lap) { last_lap = true; xmas_sfx("bell"); xmas_games_music(1.28); }
            }
            else tell(_p, "LAP " + string(_lap + 1), c_white, 45);
        }
        if (_a.dist < _goal && _b.dist < _goal) return;
        winner = (_a.dist == _b.dist) ? 2 : leader();
        time = t;
        behind = abs(_a.dist - _b.dist);
        let_go(_a);
        let_go(_b);
        for (var _i = 0; _i < 2; _i++) { snakes[_i].lick_t = 0; snakes[_i].boost_t = 0; }
        cheer = [400, 400];
        sound("boss_win");
        if (winner == 2) return;
        tell(snakes[winner], "HISS-TORIC!", make_colour_rgb(255, 230, 120), 110);
    };

    /// After the finish: the winner turns pirouettes, the other one slides into the snow.
    static step_end = function()
    {
        end_t++;
        if (winner < 2)
        {
            var _l = snakes[1 - winner];
            if (end_t == 20 && _l.state == "skate")
            {
                var _sp = spot(_l.x, _l.y);
                fling(_l, -dsin(_sp.ang), dcos(_sp.ang), 11, 200);
                tell(_l, "NOOO!", make_colour_rgb(255, 170, 120), 60);
            }
        }
        if (end_t mod 16 == 1)
        {
            var _x = random_range(60, 900), _y = random_range(36, 130), _hue = irandom(255);
            puff(_x, _y, 26, make_colour_hsv(_hue, 170, 255), 5);
            puff(_x, _y, 12, make_colour_hsv((_hue + 90) mod 256, 110, 255), 3);
            if (end_t mod 32 == 1) xmas_sfx("boom");
        }
        if (end_t < 210) return;
        phase = "over";
        if (winner < 2) xmas_games_won(snakes[winner].who);
    };

    // ---------- The body ----------

    /// The body follows like a rope.
    static body = function(_p)
    {
        var _px = _p.x, _py = _p.y, _pz = _p.z;
        for (var _i = 0; _i < array_length(_p.segs); _i++)
        {
            var _s = _p.segs[_i], _d = point_distance(_px, _py, _s[0], _s[1]);
            if (_d > 13)
            {
                _s[@ 0] = _px + (_s[0] - _px) / _d * 13;
                _s[@ 1] = _py + (_s[1] - _py) / _d * 13;
            }
            _s[@ 2] = lerp(_s[2], _pz, 0.4);
            _px = _s[0];
            _py = _s[1];
            _pz = _s[2];
        }
    };

    // ---------- Drawing ----------

    static draw = function()
    {
        var _m = matrix_get(matrix_world), _s = 640 / SKATE_W;
        var _ox = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0, _oy = (shake > 0 && !paused) ? random_range(-1, 1) * shake * 0.12 : 0;
        draw_clear(make_colour_rgb(28, 24, 76));
        matrix_set(matrix_world, matrix_multiply(matrix_build(_ox, _oy, 0, 0, 0, 0, _s, _s, 1), _m));
        draw_sprite_ext(spr_xmas_rink, 0, 0, 0, SKATE_W / sprite_get_width(spr_xmas_rink), SKATE_H / sprite_get_height(spr_xmas_rink), 0, c_white, 1);
        draw_crowd();
        draw_ice();
        for (var _i = 0; _i < 2; _i++) if (snakes[_i].state == "skate") draw_mirror(snakes[_i]);

        // Everything that stands on the rink, from far to near.
        var _all = [{ y: 0, f: draw_island, a: undefined }];
        for (var _i = 0; _i < 2; _i++) array_push(_all, { y: snakes[_i].y, f: draw_skater, a: snakes[_i] });
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].fly <= 0) array_push(_all, { y: things[_i].y, f: draw_thing, a: things[_i] });
        if (machine.on) array_push(_all, { y: machine.y, f: draw_machine, a: machine });
        array_sort(_all, function(_a, _b) { return sign(_a.y - _b.y); });
        for (var _i = 0; _i < array_length(_all); _i++) { var _f = _all[_i].f; _f(_all[_i].a); }
        for (var _i = 0; _i < 2; _i++) draw_tongue(snakes[_i]);
        draw_strings();
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].fly > 0) draw_flying(things[_i]);

        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        // Snow, falling gently.
        draw_set_colour(c_white);
        draw_set_alpha(0.55);
        for (var _i = 0; _i < 60; _i++) draw_circle((_i * 71.9 + sin(t * 0.01 + _i) * 24 + SKATE_W) mod SKATE_W, (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod SKATE_H, 1 + (_i mod 3) * 0.6, false);
        draw_set_alpha(1);
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
        matrix_set(matrix_world, _m);
        if (phase == "over") { draw_over(); return; }
        for (var _i = 0; _i < 2; _i++) draw_score(snakes[_i]);
        if (paused) { draw_paused(); return; }
        if (phase == "ready")
        {
            draw_set_colour(c_black);
            draw_set_alpha(0.55);
            draw_roundrect_ext(96, 112, 544, 246, 20, 20, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
            draw_ready();
            hud_text(320, 122, "ROCKIN' AROUND THE HISS-MAS TREE", 0.48, fa_center, make_colour_rgb(160, 255, 200));
            body_text(320, 226, string(rules.laps) + " laps! Bump your rival into the snow, or pull them back by the tail.", c_white, fa_center);
        }
        else if (winner >= 0 && end_t > 30) xmas_rainbow_text(320, 96, (winner == 2) ? "A DEAD HEAT!" : obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", 1.1);
    };

    /// The penguins in the stands. They rise as the snake in front goes by, and go wild for their own one.
    static draw_crowd = function()
    {
        var _lead = snakes[leader()], _at = at(_lead.x, _lead.y), _by = _lead.state == "skate" && _lead.y < -60 && phase == "go";
        for (var _i = 0; _i < array_length(seats); _i++)
        {
            var _s = seats[_i], _joy = cheer[_s.who] > 0, _wave = _by && abs(_at[0] - _s.x) < 62;
            var _hop = _joy ? abs(dsin(t * 9 + _s.odd)) * 9 : (_wave ? 6 * dcos((_at[0] - _s.x) / 62 * 90) : dsin(t * 2 + _s.odd) * 0.8);
            draw_sprite_ext(spr_xmas_fan, _s.who * 2 + ((_joy || _wave) ? 1 : 0), _s.x, _s.y - max(0, _hop), _s.s, _s.s, _joy ? dsin(t * 7 + _s.odd) * 6 : 0, merge_colour(c_white, make_colour_rgb(150, 140, 220), 0.25), 1);
        }
        xmas_lights(436, 82, 552, 80, 5, 9, 2.6);
        xmas_lights(552, 80, 668, 80, 5, 9, 2.6);
        xmas_lights(668, 80, 784, 80, 5, 9, 2.6);
        xmas_lights(784, 80, 898, 82, 5, 9, 2.6);
        if (cards.t <= 0) return;
        for (var _k = 0; _k < 3; _k++)
        {
            var _s = seats[clamp(cards.seats[_k], 0, array_length(seats) - 1)], _up = min(1, (130 - cards.t) / 8, cards.t / 8), _y = _s.y - 26 - 24 * _up;
            draw_set_alpha(_up);
            draw_set_colour(make_colour_rgb(42, 26, 48));
            draw_roundrect_ext(_s.x - 19, _y - 13, _s.x + 19, _y + 13, 6, 6, false);
            draw_set_colour(c_white);
            draw_roundrect_ext(_s.x - 17, _y - 11, _s.x + 17, _y + 11, 5, 5, false);
            draw_set_alpha(1);
            hud_text(_s.x, _y - 10, cards.text[_k], 0.5, fa_center, make_colour_rgb(255, 120, 110), _up);
        }
    };

    /// The smooth ice behind the machine, and the scratches.
    static draw_ice = function()
    {
        for (var _i = 0; _i < array_length(shine); _i++)
        {
            var _s = shine[_i], _a = at(_s.x, _s.y), _k = min(1, _s.life / 120);
            draw_set_alpha(0.2 * _k);
            draw_set_colour(make_colour_rgb(196, 246, 255));
            draw_ellipse(_a[0] - 34 * _a[2], _a[1] - 17 * _a[2], _a[0] + 34 * _a[2], _a[1] + 17 * _a[2], false);
            if ((_i + t div 8) mod 9 == 0)
            {
                draw_set_alpha(0.8 * _k);
                draw_set_colour(c_white);
                var _x = _a[0] + dsin(_i * 77) * 20, _y = _a[1] + dcos(_i * 77) * 9;
                draw_line_width(_x - 4, _y, _x + 4, _y, 1.2);
                draw_line_width(_x, _y - 4, _x, _y + 4, 1.2);
            }
        }
        draw_set_colour(c_white);
        for (var _i = 0; _i < array_length(marks); _i++)
        {
            var _k = marks[_i];
            draw_set_alpha(min(0.5, _k.life / 700));
            draw_line_width(_k.x1, _k.y1, _k.x2, _k.y2, 1.2);
        }
        draw_set_alpha(1);
        // Where something is about to land.
        for (var _i = 0; _i < array_length(things); _i++)
        {
            var _h = things[_i];
            if (_h.fly <= 0) continue;
            var _a = at(_h.x, _h.y), _r = lerp(24, 12, _h.fly / 75) * _a[2];
            draw_set_colour(make_colour_rgb(30, 30, 90));
            draw_set_alpha(0.35);
            draw_ellipse(_a[0] - _r, _a[1] - _r * 0.45, _a[0] + _r, _a[1] + _r * 0.45, false);
            draw_set_alpha(1);
        }
        draw_set_colour(c_white);
    };

    /// The big tree on its island, with presents and a snowman.
    static draw_island = function()
    {
        var _a = at(0, 0);
        draw_sprite_ext(spr_xmas_snowman, 0, _a[0] - 122, _a[1] + 4, 0.66, 0.72, sin(t * 0.03) * 2, c_white, 1);
        draw_sprite_ext(spr_xmas_bigtree, ((t div 30) mod 2 == 0) ? 1 : 0, _a[0], _a[1] + 6, 0.5, 0.52, 0, c_white, tree_seen);
        draw_sprite_ext(spr_xmas_gifts, 0, _a[0] + 58, _a[1] - 12, 0.8, 0.8, 0, c_white, 1);
        draw_sprite_ext(spr_xmas_present, 0, _a[0] - 52, _a[1] + 14, 0.34, 0.34, 0, c_white, 1);
    };

    /// Strings of lights from the tree's top to the lamps round the rink.
    static draw_strings = function()
    {
        static _posts = [[-330, -290], [-470, -120], [330, -290], [470, -120]];       // (on the rink)
        var _a = at(0, 0);
        for (var _i = 0; _i < 4; _i++)
        {
            var _p = at(_posts[_i][0], _posts[_i][1]);
            draw_sprite_ext(spr_xmas_lamp, 0, _p[0], _p[1], 0.72, 0.72, 0, c_white, 1);
            draw_set_alpha(1);
            xmas_lights(_a[0], _a[1] - 172, _p[0], _p[1] - 60, 7 + (_i mod 2) * 3, 17, 2.4);
        }
    };

    static draw_thing = function(_h)
    {
        var _a = at(_h.x, _h.y), _s = _a[2];
        draw_shadow(_a[0], _a[1], 19 * _s);
        var _blink = (_h.age > 1380 && (t div 4) mod 2 == 0) ? 0.4 : 1;
        if (_h.kind == "cocoa")
        {
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.4 + 0.15 * sin(t * 0.12));
            draw_circle_colour(_a[0], _a[1] - 14 * _s, 34 * _s, make_colour_rgb(255, 180, 80), c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
            draw_sprite_ext(spr_xmas_cocoa, 0, _a[0], _a[1] + (2 - abs(sin(t * 0.08)) * 5) * _s, 0.95 * _s, 0.95 * _s, sin(t * 0.08) * 6, c_white, _blink);
        }
        else draw_present(_h, _a[0], _a[1] + 5 * _s, _s, 0, _blink);
    };

    static draw_present = function(_h, _x, _y, _s, _ang, _alpha = 1)
    {
        static _cols = [c_white, make_colour_rgb(255, 214, 140), make_colour_rgb(255, 170, 230), make_colour_rgb(210, 200, 255)];
        draw_sprite_ext(spr_xmas_present, 0, _x, _y, 0.4 * _s, 0.4 * _s, _ang, _cols[_h.look], _alpha);
    };

    /// Something on its way from a penguin to the ice.
    static draw_flying = function(_h)
    {
        var _q = 1 - _h.fly / 75, _f = seats[_h.from], _a = at(_h.x, _h.y);
        var _x = lerp(_f.x, _a[0], _q), _y = lerp(_f.y - 20, _a[1], _q) - dsin(180 * _q) * 70, _s = lerp(0.6, _a[2], _q);
        if (_h.kind == "cocoa") draw_sprite_ext(spr_xmas_cocoa, 0, _x, _y, _s, _s, dsin(_q * 720) * 24, c_white, 1);
        else draw_present(_h, _x, _y, _s, _q * 360);
    };

    static draw_machine = function(_m)
    {
        var _a = at(_m.x, _m.y), _s = _a[2];
        draw_shadow(_a[0], _a[1] + 4 * _s, 74 * _s);
        draw_sprite_ext(spr_xmas_icemachine, 0, _a[0], _a[1] + (18 + sin(t * 0.6) * 0.8) * _s, _m.face * 0.98 * _s, 0.98 * _s, 0, c_white, 1);
    };

    static draw_shadow = function(_x, _y, _r, _alpha = 0.3)
    {
        draw_set_colour(make_colour_rgb(30, 30, 90));
        draw_set_alpha(_alpha);
        draw_ellipse(_x - _r, _y - _r * 0.36, _x + _r, _y + _r * 0.36, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// Snake _p's picture in the ice.
    static draw_mirror = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _n = array_length(_p.segs);
        for (var _k = _n; _k >= 1; _k--)
        {
            var _g = _p.segs[_k - 1], _a = at(_g[0], _g[1], -_g[2]), _s = (1 - _k / (_n + 2) * 0.45) * _a[2] * SKATE_SIZE;
            draw_sprite_ext((_k == _n) ? _sn.tail : _sn.body, 0, _a[0], _a[1] + 24 * _a[2], _s, -_s, 0, c_white, 0.16);
        }
        var _a = at(_p.x, _p.y, -_p.z), _s = _a[2] * SKATE_SIZE;
        draw_sprite_ext(_sn.head, 0, _a[0], _a[1] + 28 * _a[2], _p.face * _s, -_s, 0, c_white, 0.18);
    };

    /// Snake _p on its skates (or in the snow).
    static draw_skater = function(_p)
    {
        if (_p.state == "out" && _p.out_t >= 18 && (_p.out_t < 18 + SKATE_STUCK || winner >= 0)) { draw_stuck(_p); return; }
        var _sn = obj_game.xmas.snakes[_p.who], _n = array_length(_p.segs), _won = winner == _p.pid && end_t > 24;
        var _alpha = (_p.safe_t > 0 && _p.safe_t < 900 && (t div 4) mod 2 == 0 && winner < 0) ? 0.55 : 1;
        var _go = (phase == "go") ? min(1, _p.pace / 3) : 0, _low = _p.tuck ? 5 : 0, _w = t * 0.16;
        // (The winner turns pirouettes, and its body goes round it.)
        var _px = [], _py = [], _ps = [];
        for (var _k = 0; _k <= _n; _k++)
        {
            var _x = _p.x, _y = _p.y, _z = _p.z;
            if (_k > 0) { var _g = _p.segs[_k - 1]; _x = _g[0]; _y = _g[1]; _z = _g[2]; }
            if (_won && _k > 0)
            {
                var _q = min(1, (end_t - 24) / 30), _turn = end_t * 13 - _k * 46;
                _x = lerp(_x, _p.x + dcos(_turn) * (8 + _k * 4), _q);
                _y = lerp(_y, _p.y + dsin(_turn) * (8 + _k * 4), _q);
            }
            var _a = at(_x, _y, _z);
            array_push(_px, _a[0]);
            array_push(_py, _a[1]);
            array_push(_ps, _a[2]);
            var _f = at(_x, _y);
            draw_shadow(_f[0], _f[1] + 11 * _f[2], ((_k == 0) ? 17 : 12) * _f[2], 0.2);
        }
        var _far = (abs(angle_difference(_p.h, -90)) < 70);     // (it goes away from the players: then its head is behind its body)
        if (_far && !_won) draw_head(_p, _sn, _px[0], _py[0], _ps[0], _low, _alpha, _won, _go, _w);
        for (var _k = _n; _k >= 1; _k--)
        {
            var _tail = _k == _n, _s = (1 - _k / (_n + 2) * 0.45 + (_tail ? 0.2 : 0)) * _ps[_k] * SKATE_SIZE;
            if (_k == 4) draw_sprite_ext(spr_xmas_skate, 0, _px[_k] - dsin(t * 9) * 3 * _go * _ps[_k], _py[_k] + 3 * _ps[_k], _p.face * _ps[_k], _ps[_k], 0, c_white, _alpha);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _px[_k], _py[_k] + (sin(_w + _k * 1.1) * 1.6 * _go + _low * 0.5) * _ps[_k], _s, _s * (_p.tuck ? 0.86 : 1), 0, c_white, _alpha);
        }
        if (!_far || _won) draw_head(_p, _sn, _px[0], _py[0], _ps[0], _low, _alpha, _won, _go, _w);
        if (_p.draft > 0.4 || _p.boost_t > 0)
        {
            // The wind goes by.
            draw_set_alpha(0.5);
            for (var _k = 0; _k < 3; _k++)
            {
                var _b = 34 + ((t * 5 + _k * 23) mod 46), _u = (_k - 1) * 15;
                var _a1 = at(_p.x - dcos(_p.h) * _b - dsin(_p.h) * _u, _p.y - dsin(_p.h) * _b + dcos(_p.h) * _u, 12), _a2 = at(_p.x - dcos(_p.h) * (_b + 20) - dsin(_p.h) * _u, _p.y - dsin(_p.h) * (_b + 20) + dcos(_p.h) * _u, 12);
                draw_line_width(_a1[0], _a1[1], _a2[0], _a2[1], 1.6);
            }
            draw_set_alpha(1);
        }
        if (_p.note_t <= 0 && winner < 0) hud_text(_px[0], _py[0] - 50 * _ps[0], label(_p.pid), 0.4, fa_center, _sn.colour);
    };

    static draw_head = function(_p, _sn, _x, _y, _s, _low, _alpha, _won, _go, _w)
    {
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_won || _p.boost_t > 0 || _p.lick_t > 0 || _p.tow_t > 0) _f = 2;
        if (_p.knock_t > 0 || _p.state == "out" || snakes[1 - _p.pid].tow_t > 0) _f = 3;
        var _wide = _won ? dcos(end_t * 13) : _p.face, _turn = _p.spin;
        if (abs(_wide) < 0.15) _wide = 0.15;
        if (_turn == 0 && !_won) _turn = -dsin(_p.h) * 26 * _p.face + sin(_w) * 3 * _go - (_p.tuck ? 8 * _p.face : 0);
        draw_sprite_ext(spr_xmas_skate, 0, _x + dsin(t * 9) * 4 * _go * _s, _y + 5 * _s, _wide * 1.1 * _s, 1.1 * _s, 0, c_white, _alpha);
        draw_sprite_ext(_sn.head, _f, _x, _y + (_low - 5 + sin(_w) * 1.2 * _go) * _s, _wide * _s * SKATE_SIZE, _s * SKATE_SIZE * (_p.tuck ? 0.9 : 1), _turn, c_white, _alpha);
    };

    /// Snake _p headfirst in the snow: only its tail looks out, and its hat has come off.
    static draw_stuck = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _a = at(_p.x, _p.y), _s = _a[2], _x = _a[0], _y = _a[1] + 8 * _s;
        for (var _k = 0; _k <= 4; _k++)
        {
            var _sway = sin(t * 0.45 + _k * 0.6) * (_k * 2.2) * _s, _z = (1.1 - _k * 0.09) * _s;
            draw_sprite_ext((_k == 4) ? _sn.tail : _sn.body, 0, _x + _sway, _y - (12 + _k * 9.5) * _s, _z, _z, 0, c_white, 1);
        }
        draw_sprite_ext(spr_xmas_heap, 0, _x, _y + 5 * _s, 0.42 * _s, 0.36 * _s, 0, c_white, 1);
        draw_sprite_ext(spr_xmas_hat, _p.who, _x + 34 * _s, _y - 2 * _s, 0.8 * _s, 0.8 * _s, -14, c_white, 1);
        if (winner < 0 && _p.note_t <= 0 && (t div 10) mod 2 == 0) hud_text(_x, _y - 86 * _s, xmas_first_key(control_set(_p.pid, 2), "jump") + "!", 0.5, fa_center, _sn.colour);
    };

    /// The tongue: a pink ribbon, over the ice to its tip or to the snake it holds.
    static draw_tongue = function(_p)
    {
        if (_p.lick_t <= 0 && _p.tow_t <= 0) return;
        var _a = at(_p.x + dcos(_p.h) * 12, _p.y + dsin(_p.h) * 12, _p.z + 4), _b = at(_p.tip_x, _p.tip_y, 6), _w = (_a[2] + _b[2]) / 2;
        for (var _l = 0; _l < 2; _l++)
        {
            draw_set_colour((_l == 0) ? make_colour_rgb(140, 10, 40) : make_colour_rgb(255, 90, 130));
            var _ox = _a[0], _oy = _a[1];
            for (var _k = 1; _k <= 8; _k++)
            {
                var _q = _k / 8, _x = lerp(_a[0], _b[0], _q), _y = lerp(_a[1], _b[1], _q) + dsin(180 * _q) * ((_p.tow_t > 0) ? sin(t * 0.9) * 3 : 0);
                draw_line_width(_ox, _oy - _l, _x, _y - _l, (5.4 - _l * 2.2) * _w);
                _ox = _x;
                _oy = _y;
            }
            draw_circle(_b[0], _b[1] - _l, (5.4 - _l * 1.6) * _w, false);
        }
        draw_set_colour(c_white);
        var _o = snakes[1 - _p.pid];
        if (_p.tow_t > 0 && _o.note_t <= 0 && (t div 8) mod 2 == 0) hud_text(_b[0], _b[1] - 62 * _b[2], xmas_first_key(control_set(_o.pid, 2), "jump") + "!", 0.5, fa_center, obj_game.xmas.snakes[_o.who].colour);
    };

    static draw_note = function(_p)
    {
        if (_p.note_t <= 0 || phase == "over") return;
        var _a = at(_p.x, _p.y, _p.z), _w = string_length(_p.note) * 9;
        // (Side by side, the nearer one's goes under it.)
        var _o = snakes[1 - _p.pid], _under = _o.note_t > 0 && abs(_o.x - _p.x) < 130 && abs(_o.y - _p.y) < 90 && (_p.y > _o.y || (_p.y == _o.y && _p.pid == 1));
        hud_text(clamp(_a[0], _w + 4, SKATE_W - _w - 4), clamp(_a[1] + (_under ? 22 : -64) * _a[2], 70, SKATE_H - 30), _p.note, 0.6, fa_center, _p.note_col, min(1, _p.note_t / 15));
    };

    /// Player _p's name, its round and its place, and when its tongue is ready again (640 x 360).
    static draw_score = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _left = _p.pid == 0, _al = _left ? fa_left : fa_right, _x = _left ? 8 : 632, _dir = _left ? 1 : -1;
        var _lead = leader() == _p.pid, _gold = make_colour_rgb(255, 230, 120);
        hud_text(_x, 4, _left ? label(0) + " " + _sn.name : _sn.name + " " + label(1), 0.42, _al, _sn.colour);
        hud_text(_x, 20, "LAP " + string(lap_of(_p)) + "/" + string(rules.laps), 0.42, _al, (lap_of(_p) == rules.laps) ? _gold : c_white);
        if (phase == "go") hud_text(_x + _dir * 84, 18, _lead ? "1ST" : "2ND", 0.52, _al, _lead ? _gold : make_colour_rgb(200, 210, 240));
        // The way still to go, as a thin candy cane.
        var _q = clamp(_p.dist / (rules.laps * SKATE_LAP), 0, 1), _x2 = _x + _dir * 110;
        draw_set_colour(make_colour_rgb(20, 16, 50));
        draw_roundrect_ext(min(_x, _x2) - 1, 38, max(_x, _x2) + 1, 44, 5, 5, false);
        draw_set_colour(_sn.colour);
        if (_q > 0.02) draw_roundrect_ext(min(_x, _x + _dir * 110 * _q), 39, max(_x, _x + _dir * 110 * _q), 43, 4, 4, false);
        draw_set_colour(c_white);
    };

    /// _steps as minutes and seconds: "1:02.4".
    static clock = function(_steps)
    {
        var _s = _steps / 60, _r = floor(_s mod 60);
        return string(floor(_s / 60)) + ":" + ((_r < 10) ? "0" : "") + string(_r) + "." + string(floor(frac(_s) * 10));
    };

    static draw_over = function()
    {
        if (!draw_results((winner == 2) ? "A DEAD HEAT!" : obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", "REMATCH")) return;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _won = winner == _i || winner == 2;
            draw_result(_i, _p.who, _won, true, _won ? clock(time) : string(max(1, ceil(behind / 20))) + " M BEHIND");
            body_text(210 + _i * 220, 250, (_p.falls == 0) ? "Never in the snow" : "In the snow: " + string(_p.falls) + ((_p.falls == 1) ? " time" : " times"), make_colour_rgb(190, 210, 255), fa_center);
        }
    };
}
