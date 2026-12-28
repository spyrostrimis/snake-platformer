/// ROCKIN' AROUND THE HISS-MAS TREE: the ice-skating race of the HISS-MAS GAMES (see scr_xmas_games), for two snakes
/// on one PC, on one screen: rounds of an ice rink, with the penguins in the stands. The rinks (xmas_skate_levels):
///     1: the neighbourhood's, at dusk, with the children's snowman in the middle.
///     2: the town's winter fair, at night: a bit bigger, with a carousel in the middle that throws huge Christmas balls.
///
/// The snakes skate by themselves, anticlockwise, and follow the rink. Left steers to the snowman (the short way round),
/// Right to the outside; in the bends the ice carries them outwards. Down tucks (faster, but turns less), Jump hops.
///     The edges: beyond a red line the ice is dusted with snow, which slows a snake a lot, and then come the boards: a
///         snake that hits them at full speed falls, a slower one comes almost to a halt. Here and there snow has buried
///         the railing and pours down onto the ice, up to the red line: into that a snake always goes, headfirst.
///     Thin ice: in two round places it cracks as the first snake goes over it, and breaks behind that one. From then on
///         it is a hole into the lake: go round it, or jump.
///     Bump: steering into the other snake sends it sliding, into whatever is there.
///     Tongue: close behind the other snake it shoots out, winds round its tail, swings that one round behind, drags it along
///         tail first, and lets it go. Both are slower meanwhile. A jump dodges it, and tapping Jump tears loose.
///     Penguins throw hot cocoa on the ice: a burst of speed.
///     The ice machine: later on a penguin comes in with it, and at once it gets away from him and runs amok, with him
///         after it. A bump into it hurts, but the ice behind it is fast.
///     The carousel (rink 2): now and then it spins faster, and lets go of a ball or more. A ball that hits a snake in the
///         air knocks it down. One that has landed lies there for a while: jump over it, or it breaks and slows the snake.
/// A snake close behind the other one is a bit faster (it's out of the wind), and so is one that is far behind.
///
/// The whole race is one struct, obj_game.xmas.skate (HissSkate), played while obj_game's state is "xskate". Like the
/// others, nothing of it is in a room. The rink lies flat: a place on it is (x, y), the snowman at (0, 0), y growing
/// towards the players, and z is the height over the ice. at() makes that a point of the screen, in units of 960 x 540.
/// The pictures spr_xmas_rink, spr_xmas_rinkisland and spr_xmas_rinkrail are drawn with the same numbers (rink_at and the
/// RINK_ numbers in art_src/make_xmas_art.py): change both together. A rink's size (1, or 1.12 for the second one) makes
/// all of that bigger, and at() looks at it from as much farther away: so its outlines on the screen stay the same, and
/// the snakes and everything else get smaller.
#macro SKATE_W 960
#macro SKATE_H 540
// (size is that of the race's rink: these only work in HissSkate.)
#macro SKATE_S (206 * size)     // the rink's straights go from -this to this; a half circle at each end
#macro SKATE_WALL_IN (104 * size)       // how far from the middle line the inner boards are...
#macro SKATE_IN (149 * size)    // ... the inner red line...
#macro SKATE_OUT (274 * size)   // ... the outer red line...
#macro SKATE_WALL_OUT (298 * size)      // ... and the outer boards
#macro SKATE_GATE (2 * SKATE_S + pi * SKATE_MID + 118 * size)   // where on the round the gate is
#macro SKATE_MID (212 * size)   // a round is measured here...
#macro SKATE_LAP (4 * SKATE_S + 2 * pi * SKATE_MID)     // ... and so long (about 2156 at size 1; 20 is 1 m, so 108 m)
#macro SKATE_ROOM 8             // a snake this near to the boards hits them
#macro SKATE_SIZE 1.15          // the snakes' size
#macro SKATE_BASE 4.3           // speed...
#macro SKATE_TUCK 5.0           // ... tucked...
#macro SKATE_BOOST 6.2          // ... and with cocoa
#macro SKATE_COCOA 100          // steps of it
#macro SKATE_FAST 1.13          // the ice behind the machine makes a snake faster by this...
#macro SKATE_DUST 0.45          // ... the dusted ice beyond the lines slower by this...
#macro SKATE_DRAFT 1.06         // ... skating close behind the other one by this...
#macro SKATE_CHASE 0.08         // ... and being far behind by up to this much
#macro SKATE_TURN 2.6           // degrees a steering snake turns in a step...
#macro SKATE_FOLLOW 2.2         // ... and one that only follows the rink
#macro SKATE_ANGLE 34           // how far from the rink's way Left and Right steer
#macro SKATE_GRIP 0.12          // how fast the way it slides follows the way it looks
#macro SKATE_JUMP 3.5           // the jump...
#macro SKATE_FALL 0.17          // ... and the pull down
#macro SKATE_TOUCH 32           // two snakes this near bump...
#macro SKATE_HARD 0.9           // ... if they meet at least this fast (else they only push)
#macro SKATE_STUCK 80           // steps a snake is stuck in a pile of snow...
#macro SKATE_COLD 95            // ... in the lake...
#macro SKATE_DOWN 46            // ... or lies on the ice, after the boards...
#macro SKATE_TAP 8              // ... less so many for each tap of Jump
#macro SKATE_CRASH (0.8 * SKATE_BOOST)  // faster than this (4 fifths of the most there is) a snake falls at the boards...
#macro SKATE_HALT 0.4           // ... else this is the speed they leave it
#macro SKATE_PILE 54            // a pile of snow reaches so far along the boards, from its middle...
#macro SKATE_HOLE 27            // ... and so wide is a hole, from its middle
#macro SKATE_SAFE 80            // steps nothing can bump it afterwards
#macro SKATE_REACH 70           // how far the tongue gets, from the middle of the head: the other snake has to be close...
#macro SKATE_LICK 6             // ... in so many steps
#macro SKATE_WRAP 14            // ... so many more to wind round the tail...
#macro SKATE_SWING 34           // ... and to swing the other snake round behind
#macro SKATE_TOW 125            // steps it can hold the other snake at most, with those
#macro SKATE_KNOT 3             // the part of the body it holds
#macro SKATE_TEAR 7             // taps of Jump that tear loose
#macro SKATE_MACHINE 4.7        // the ice machine's speed, on its own
#macro SKATE_BALL 27            // a Christmas ball, from its middle
#macro SKATE_BALL_FLY 70        // steps it flies...
#macro SKATE_BALL_HIGH 80       // ... how high...
#macro SKATE_BALL_STAY 420      // ... and steps it lies there
#macro SKATE_BALL_LEAP 20       // a snake this high over the ice clears one that lies there
#macro SKATE_WIND 80            // steps the carousel spins faster before the last ball of a turn is off

/// The rinks, from easy to hard. size: how big; tip: shown before the start; stands: where the penguins sit, on the screen:
/// [from x, to x, the foot's y, rows] (as in the pictures); tree: the big tree there; crowd: how many families of them
/// watch; balls: steps from one turn of the carousel's throwing to the next, about (0: no carousel), and most: how many
/// balls in one, in the end; cocoa: steps from one mug to the next,
/// about; machine: the round of the snake in front in which the ice machine comes out (0: never), and amok: steps
/// it runs wild; piles: snow over the boards, [where on the round, 1 for the outer boards or -1 for the inner ones]; holes: thin
/// ice, [where on the round, how far from the middle line].
function xmas_skate_levels()
{
    static _all =
    [
        {
            name: "THE NEIGHBOURHOOD RINK", size: 1, laps: 8, crowd: 4, cocoa: 540, machine: 4, amok: 840, balls: 0, most: 0,
            tip: "Stay between the red lines, and mind the thin ice.",
            stands: [[424, 916, 186, 4]],
            piles: [[196, -1], [770, 1], [985, 1], [1400, 1], [1960, -1]],
            holes: [[476, 230], [1912, 190]],
        },
        {
            name: "THE WINTER FAIR", size: 1.12, laps: 8, crowd: 9, cocoa: 480, machine: 5, amok: 720, balls: 330, most: 3,
            tip: "Watch the shadows: the carousel throws Christmas balls!",
            stands: [[14, 186, 190, 3], [440, 872, 186, 4]],
            piles: [[220, -1], [862, 1], [1103, 1], [1568, 1], [2195, -1]],
            holes: [[533, 258], [1010, 270], [2140, 213]],
        },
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

/// After a race: on to the next rink, or the last one again.
function xmas_skate_again() { xmas_skate_start(min(obj_game.xmas.skate.level + 1, array_length(xmas_skate_levels()) - 1)); }

function xmas_skate_free() { obj_game.xmas.skate = undefined; }

/// One step of the state "xskate" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_skate_step(_menu, _pause)
{
    var _race = obj_game.xmas.skate;
    xmas_event_step(_race, _menu, _pause, xmas_skate_again, xmas_skate_free);
    // After a race a rink's number starts that one, as on the cards' page.
    if (_race != obj_game.xmas.skate || _race.phase != "over" || _race.over_t <= 70) return;
    for (var _i = 0; _i < array_length(xmas_skate_levels()); _i++) if (keyboard_check_pressed(ord("1") + _i)) { obj_game.play_sfx(obj_game.sfx.select); xmas_skate_start(_i); return; }
}

/// Draws the race over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_skate_draw() { obj_game.xmas.skate.draw(); }

/// The penguins in the _stands (see xmas_skate_levels), _n families of them, here and there: { x, y, s (size), who (their
/// snake), kid, odd }.
function xmas_skate_crowd(_n, _stands)
{
    var _all = [], _taken = [], _long = 0;
    for (var _i = 0; _i < array_length(_stands); _i++) { _long += _stands[_i][1] - _stands[_i][0] - 30; array_push(_taken, [[], [], [], []]); }
    for (var _f = 0; _f < _n; _f++)
    {
        // One or two grown-ups, and the small ones between them and beside them.
        var _who = irandom(1), _kin = [false], _wide = 0;
        repeat (irandom_range(1, 3)) array_push(_kin, true);
        if (irandom(2) > 0) array_push(_kin, false);
        for (var _i = 0; _i < array_length(_kin); _i++) _wide += _kin[_i] ? 21 : 31;
        for (var _try = 0; _try < 40; _try++)
        {
            // (Each family about its own part of the stands, so that they're scattered; anywhere if that is full.)
            var _at = (_try < 20) ? _long / _n * (_f + random(1)) : random(_long), _b = 0;
            while (_b < array_length(_stands) - 1 && _at > _stands[_b][1] - _stands[_b][0] - 30) { _at -= _stands[_b][1] - _stands[_b][0] - 30; _b++; }
            var _st = _stands[_b], _row = irandom(_st[3] - 1), _low = _st[0] + 12 + _row * 5, _high = _st[1] - 18 - _row * 5 - _wide, _ok = _high >= _low;
            var _x = clamp(_st[0] + 12 + _at - _wide / 2, _low, _high), _row_taken = _taken[_b][_row];
            for (var _i = 0; _i < array_length(_row_taken); _i++) if (_x < _row_taken[_i][1] + 26 && _x + _wide > _row_taken[_i][0] - 26) _ok = false;
            if (!_ok) continue;
            array_push(_row_taken, [_x, _x + _wide]);
            for (var _i = 0; _i < array_length(_kin); _i++)
            {
                var _w = _kin[_i] ? 21 : 31;
                array_push(_all, { x: _x + _w / 2, y: _st[2] - 11 - _row * 23, s: (_kin[_i] ? random_range(0.56, 0.7) : 0.86) - _row * 0.03, who: _who, kid: _kin[_i], odd: irandom(359) });
                _x += _w;
            }
            break;
        }
    }
    array_sort(_all, function(_a, _b) { return _a.y - _b.y; });
    return _all;
}

/// A race. _first: player 1's snake (0 Peto, 1 Sockee); _level: which rink.
function HissSkate(_first, _level) : HissEvent() constructor
{
    level = _level;
    rules = xmas_skate_levels()[_level];
    size = rules.size;
    end_t = 0;                  // steps since the first one got home
    time = 0;                   // steps it took
    behind = 0;                 // how far the other one still had to go
    last_lap = false;
    shake = 0;
    marks = [];                 // scratches in the ice, on the screen: { x1, y1, x2, y2, life }
    mugs = [];                  // of cocoa, on the ice, or on their way there: { x, y, fly (steps left), from (seat), age }
    cocoa_t = 260;              // steps until the next one is thrown
    machine = { state: "off", x: 0, y: 0, z: 0, dir: 0, pace: 0, t: 0, turn: 0, turn_t: 0, face: -1 };      // off | in | amok | leave | out | done
    man = { on: false, x: 0, y: 0, z: 0, p: SKATE_GATE, r: 0, pace: 0, slip_t: 0, face: 1, note: "", note_t: 0 };    // the penguin it gets away from
    shine = [];                 // the smooth ice behind it: { x, y, life }
    // The carousel: how far it has turned, how fast, steps until its next throws, steps left of those (0: none), balls to
    // throw in them, how big the four on it are again (0 to 1), and how well it can be seen (less with a snake behind it).
    fair = { turn: 0, spin: 1.1, t: 300, wind: 0, left: 0, grown: [1, 1, 1, 1], show: 1 };
    balls = [];                 // { x, y, z, from_x, from_y, from_z, to_x, to_y, fly (steps so far), look, age (steps it has lain there) }
    cheer = [0, 0];             // steps the fans of Peto and of Sockee are still beside themselves
    cards = { t: 0, seats: [0, 0, 0], text: ["10", "10", "10"] };       // the judges' cards, after a fall
    seats = xmas_skate_crowd(rules.crowd, rules.stands);
    snakes = [];
    var _in = irandom(1);       // who starts on the inside; the other one a bit ahead
    for (var _i = 0; _i < 2; _i++)
    {
        var _x = (_i == _in) ? -62 : -34, _y = ((_i == _in) ? 188 : 242) * size;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : 1 - _first,
            x: _x, y: _y, z: 0, vx: 0, vy: 0, vz: 0,
            h: 0,                                   // the way it looks: 0 right, 90 to the players, 180 left, 270 away
            pace: 0,                                // the speed it skates at
            p: SKATE_LAP + _x, dist: _x,            // where on the round it is, and how far it has got in all
            state: "skate",                         // skate | held (dragged by the other one's tongue) | out
            how: "", out_t: 0, fly: 0, stuck: 0, hop: 0,    // out: "snow", "water" or "down", for how long, and steps it flies, sticks, and hops back
            tuck: false, steer: 0, face: 1, draft: 0, fast: false, dust: false,
            knock_t: 0,                             // steps without control
            spin: 0,                                // its head turns round while it slides
            rail_t: 0,                              // above 0: it is, or just was, at the boards
            safe_t: 0, boost_t: 0, buffer: 0, blink: 0, cold_t: 0,
            from_x: 0, from_y: 0, to_x: 0, to_y: 0,
            lick_t: 0, lick_a: 0, lick_far: SKATE_REACH, lick_cd: 0,    // the tongue: steps it is out, which way, how far, steps until the next time
            tip_x: 0, tip_y: 0,
            tow_t: 0, tears: 0,                     // steps it has held the other one; how often that one tapped Jump
            tow_a: 0, tow_r: 0, tow_side: 1,        // where that one was as it was caught: how far ahead, how far out; the side it swings round
            falls: 0,                               // how often it fell, any way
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
        var _s = 1000 / (1131 - _y / size);
        return [480 + _x / size * _s, -225 + (600 - _z / size) * _s, _s / size];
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

    /// True beyond the red lines, _r from the middle line.
    static dusty = function(_r) { return _r < SKATE_IN || _r > SKATE_OUT; };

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
            move_ice();
            move_machine();
            move_mugs();
            move_balls();
            check_laps();
        }
        else if (winner >= 0) { move_machine(); move_balls(); step_end(); }
        if (rules.balls > 0) move_carousel();
        for (var _i = 0; _i < 2; _i++) body(snakes[_i]);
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
        if (_p.cold_t > 0 && _p.state == "skate") _p.cold_t--;
        if (phase != "go") return;
        if (_p.state == "out") { move_out(_p, _in); return; }
        if (_p.state == "held") { hauled(_p, _in); return; }

        var _o = snakes[1 - _p.pid], _free = _p.knock_t <= 0 && winner < 0, _ground = _p.z <= 0;
        var _sp = spot(_p.x, _p.y), _held = _o.tow_t > 0;
        if (_p.knock_t > 0 && --_p.knock_t == 0) { _p.spin = 0; _p.pace = min(_p.pace, 2.4); }
        if (_p.boost_t > 0) _p.boost_t--;
        if (_p.rail_t > 0) _p.rail_t--;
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
        if (_p.tow_t > 0) _max = SKATE_BASE * 0.72;
        if (_held) _max = SKATE_BASE * 0.6;
        var _was = _p.dust;
        _p.dust = _ground && dusty(_sp.r);
        if (_p.dust)
        {
            _max *= SKATE_DUST;
            if (!_was) xmas_sfx("scrape");
            if (t mod 3 == 0) spray(_p.x, _p.y, 2, c_white, 1.8);
        }
        if (winner >= 0) _max = 0;
        if (_free || winner >= 0) _p.pace = approach(_p.pace, _max, (_p.pace < _max) ? ((_p.boost_t > 0) ? 0.14 : 0.045) : ((_held || _p.dust) ? 0.1 : 0.03));

        // It turns the way the rink goes, or away from that as it steers; what it slides follows.
        if (_p.knock_t <= 0)
        {
            var _rate = ((_p.steer != 0) ? SKATE_TURN : SKATE_FOLLOW) * (_p.tuck ? 0.6 : 1) * (_ground ? 1 : 0.4);
            _p.h += clamp(angle_difference(_sp.ang + _p.steer * SKATE_ANGLE, _p.h), -_rate, _rate);
            var _grip = _ground ? SKATE_GRIP : 0.012;
            _p.vx = lerp(_p.vx, dcos(_p.h) * _p.pace, _grip);
            _p.vy = lerp(_p.vy, dsin(_p.h) * _p.pace, _grip);
        }
        else
        {
            _p.vx *= _p.dust ? 0.93 : 0.955;
            _p.vy *= _p.dust ? 0.93 : 0.955;
            _p.spin += 17 * _p.face;
            if (_ground && t mod 2 == 0) spray(_p.x, _p.y, 1);
        }

        // Jumping.
        if (_free && _in.jump_pressed)
        {
            if (_held) tear(_p);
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
        if (abs(_p.vx) > 0.6) _p.face = sign(_p.vx);

        // How far it has got.
        track(_p);
        if (dangers(_p)) return;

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

    /// Notes how far snake _p has got.
    static track = function(_p)
    {
        var _now = spot(_p.x, _p.y).p;
        _p.dist += ahead(_p.p, _now);
        _p.p = _now;
    };

    /// What snake _p runs into: the boards, a pile of snow, a hole. True if that is the end of its skating for now.
    static dangers = function(_p)
    {
        var _sp = spot(_p.x, _p.y), _low = SKATE_WALL_IN + SKATE_ROOM, _high = SKATE_WALL_OUT - SKATE_ROOM;
        // (The snow first: where that lies there are no boards to hit.)
        if (winner < 0) for (var _i = 0; _i < array_length(piles); _i++)
        {
            var _h = piles[_i];
            if (point_distance(_p.x, _p.y, _h.wall_x, _h.wall_y) > (SKATE_PILE + 10) * size) continue;      // (or it would also be in it straight across the rink)
            var _along = (_p.x - _h.wall_x) * dcos(_h.ang) + (_p.y - _h.wall_y) * dsin(_h.ang), _off = max(0, (_sp.r - _h.wall_r) * _h.side);
            if (dusty(_sp.r) && sign(SKATE_MID - _sp.r) == _h.side && sqr(_along / (SKATE_PILE * size)) + sqr(_off / _h.deep) < 1)
            {
                go_out(_p, "snow", _h.x, _h.y);
                return true;
            }
        }
        if (_sp.r < _low || _sp.r > _high)
        {
            var _q = place(_sp.p, clamp(_sp.r, _low, _high));
            _p.x = _q[0];
            _p.y = _q[1];
            if (winner >= 0) { _p.vx = 0; _p.vy = 0; return false; }
            if (_p.state == "held") return false;
            if (point_distance(0, 0, _p.vx, _p.vy) > SKATE_CRASH)
            {
                // Down it goes, a bit back from them.
                _q = place(_sp.p + 16, (_sp.r > _high) ? _high - 14 : _low + 14);
                go_out(_p, "down", _q[0], _q[1]);
                return true;
            }
            // Not that fast: they stop it, and from there it slides on along them.
            var _on = _p.vx * dcos(_sp.ang) + _p.vy * dsin(_sp.ang);
            if (_p.rail_t <= 0)
            {
                _on = clamp(_on, -SKATE_HALT, SKATE_HALT);
                _p.pace = SKATE_HALT;
                _p.knock_t = min(_p.knock_t, 8);
                shake = max(shake, 3);
                sound("clank");
                spray(_p.x, _p.y, 8, c_white, 2.2, 8);
                tell(_p, choose("OOF!", "BRAKES!", "RAILING!"), make_colour_rgb(255, 230, 120), 35);
            }
            _p.rail_t = 30;
            _p.vx = dcos(_sp.ang) * _on;
            _p.vy = dsin(_sp.ang) * _on;
        }
        if (winner >= 0) return false;
        for (var _i = 0; _i < array_length(holes); _i++)
        {
            var _h = holes[_i];
            if (_h.look < 2 || _p.z > 3 || point_distance(_p.x, _p.y, _h.x, _h.y) > SKATE_HOLE) continue;
            go_out(_p, "water", _h.x, _h.y);
            return true;
        }
        return false;
    };

    /// The thin ice: it cracks under the first snake, and breaks as soon as that one's tail is off it.
    static move_ice = function()
    {
        for (var _i = 0; _i < array_length(holes); _i++)
        {
            var _h = holes[_i];
            if (_h.look == 2) continue;
            if (_h.look == 0)
            {
                for (var _k = 0; _k < 2; _k++)
                {
                    var _p = snakes[_k];
                    if (_p.state == "out" || _p.z > 3 || point_distance(_p.x, _p.y, _h.x, _h.y) > SKATE_HOLE + 4) continue;
                    _h.look = 1;
                    _h.who = _k;
                    xmas_sfx("glass");
                    spray(_h.x, _h.y, 10, make_colour_rgb(214, 240, 255), 2);
                    break;
                }
                continue;
            }
            var _s = snakes[_h.who], _on = _s.state != "out" && point_distance(_s.x, _s.y, _h.x, _h.y) < SKATE_HOLE + 12;
            for (var _k = 0; _k < array_length(_s.segs); _k++) if (_s.state != "out" && point_distance(_s.segs[_k][0], _s.segs[_k][1], _h.x, _h.y) < SKATE_HOLE + 6) _on = true;
            if (_on) continue;
            _h.look = 2;
            shake = 7;
            sound("smash");
            sound("splash");
            spray(_h.x, _h.y, 26, make_colour_rgb(190, 232, 255), 4);
            spray(_h.x, _h.y, 14, make_colour_rgb(70, 120, 210), 3.4);
        }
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
            fling(_a, -_dx, -_dy, 2 + _hard, 24);
            fling(_b, _dx, _dy, 2 + _hard, 24);
            tell(_a, "CLASH!", make_colour_rgb(255, 230, 120), 45);
            return;
        }
        var _hit = (_back || _pa > _pb) ? _a : _b, _way = (_hit == _a) ? 1 : -1, _o = snakes[1 - _hit.pid];
        fling(_o, _dx * _way, _dy * _way, min(8, 3 + _hard * 1.4), 28 + _hard * 5);
        _hit.vx -= _dx * _way * _hard * 0.6;
        _hit.vy -= _dy * _way * _hard * 0.6;
        _hit.pace *= 0.92;
        _hit.safe_t = 20;
        cheer[_hit.who] = max(cheer[_hit.who], 50);
        tell(_hit, choose("BUMP!", "HIP CHECK!", "MOVE IT!"), make_colour_rgb(160, 255, 140), 45);
        tell(_o, choose("WHOA!", "HEY!", "WAAAH!"), make_colour_rgb(255, 170, 120), 45);
    };

    /// Snake _p slides away towards (_dx, _dy), without control, for _time steps.
    static fling = function(_p, _dx, _dy, _force, _time)
    {
        let_go(snakes[0]);
        let_go(snakes[1]);
        _p.vx = _p.vx * 0.55 + _dx * _force;
        _p.vy = _p.vy * 0.55 + _dy * _force;
        _p.knock_t = round(_time);
        _p.boost_t = 0;
        _p.lick_t = 0;
        _p.pace *= 0.6;
        _p.spin = 0;
    };

    /// Snake _p is out for a while, at (_x, _y): headfirst in the "snow", in the "water", or "down" on the ice.
    static go_out = function(_p, _how, _x, _y)
    {
        let_go(snakes[0]);
        let_go(snakes[1]);
        _p.state = "out";
        _p.how = _how;
        _p.out_t = 0;
        _p.fly = (_how == "water") ? 10 : ((_how == "snow") ? 18 : 14);
        _p.stuck = (_how == "water") ? SKATE_COLD : ((_how == "snow") ? SKATE_STUCK : SKATE_DOWN);
        _p.hop = (_how == "down") ? 1 : 20;
        _p.from_x = _p.x;
        _p.from_y = _p.y;
        _p.to_x = _x;
        _p.to_y = _y;
        _p.z = 0;
        _p.vz = 0;
        _p.knock_t = 0;
        _p.boost_t = 0;
        _p.lick_t = 0;
        _p.falls++;
        if (_how == "down")
        {
            shake = 9;
            sound("bonk");
            sound("clank");
            spray(_p.x, _p.y, 14, make_colour_rgb(255, 236, 150), 3.4, 12);
        }
        else sound("whip");
    };

    /// One step of a snake that is out: it flies there, sticks, and hops back onto the ice.
    static move_out = function(_p, _in)
    {
        _p.out_t++;
        if (_p.out_t <= _p.fly)
        {
            var _k = _p.out_t / _p.fly;
            _p.x = lerp(_p.from_x, _p.to_x, _k);
            _p.y = lerp(_p.from_y, _p.to_y, _k);
            _p.z = dsin(180 * _k) * ((_p.how == "snow") ? 34 : 13);
            _p.spin += 22 * _p.face;
            if (_p.out_t < _p.fly) return;
            _p.z = 0;
            _p.spin = 0;
            track(_p);
            landed(_p);
            return;
        }
        if (winner >= 0 && _p.how != "down") return;            // (the race is over: it stays in there)
        if (_p.out_t < _p.fly + _p.stuck)
        {
            if (_p.how == "water" && t mod 9 == 0) spray(_p.x, _p.y, 2, make_colour_rgb(190, 232, 255), 1.6);
            if (_in.jump_pressed)
            {
                _p.out_t = min(_p.out_t + SKATE_TAP, _p.fly + _p.stuck - 1);
                spray(_p.x, _p.y, 5, (_p.how == "water") ? make_colour_rgb(150, 210, 255) : c_white, 2.4);
                sound((_p.how == "water") ? "splash" : "rattle");
            }
            return;
        }
        if (_p.out_t == _p.fly + _p.stuck)
        {
            // Back to the ice between the lines; from the floor it only gets up.
            var _r = spot(_p.x, _p.y).r, _to = place(_p.p + ((_p.how == "water") ? 66 : 40), (_p.how == "water") ? SKATE_MID : clamp(_r, SKATE_IN + 36, SKATE_OUT - 36));
            _p.from_x = _p.x;
            _p.from_y = _p.y;
            _p.h = _to[2];
            if (_p.how != "down")
            {
                _p.to_x = _to[0];
                _p.to_y = _to[1];
                sound("pop");
                spray(_p.x, _p.y, 16, (_p.how == "water") ? make_colour_rgb(150, 210, 255) : c_white, 3);
            }
        }
        var _q = min(1, (_p.out_t - _p.fly - _p.stuck) / _p.hop);
        _p.x = lerp(_p.from_x, _p.to_x, _q);
        _p.y = lerp(_p.from_y, _p.to_y, _q);
        _p.z = (_p.how == "down") ? 0 : dsin(180 * _q) * 30;
        if (_q < 1) return;
        _p.z = 0;
        _p.vz = 0;
        _p.state = "skate";
        _p.safe_t = SKATE_SAFE;
        if (_p.how == "water") _p.cold_t = 150;
        _p.pace = (_p.how == "down") ? 1.4 : 2.6;
        _p.vx = dcos(_p.h) * _p.pace;
        _p.vy = dsin(_p.h) * _p.pace;
        _p.old_x = _p.x;
        _p.old_y = _p.y;
        track(_p);
    };

    /// Snake _p has landed where it was thrown.
    static landed = function(_p)
    {
        var _col = make_colour_rgb(255, 170, 120);
        if (_p.how == "down") { tell(_p, choose("OUCH!", "SPLAT!", "BONK!"), _col, 45); sound("squelch"); return; }
        shake = 10;
        sound("splash");
        if (_p.how == "water")
        {
            spray(_p.x, _p.y, 30, make_colour_rgb(150, 210, 255), 4.6);
            tell(_p, "BRRRRR!", make_colour_rgb(160, 220, 255), 70);
        }
        else
        {
            sound("squelch");
            spray(_p.x, _p.y, 34, c_white, 4.4);
            tell(_p, "HEADFIRST!", _col, 70);
        }
        if (winner >= 0) return;
        // The other one's fans go wild, and the judges like it.
        cheer[snakes[1 - _p.pid].who] = 130;
        var _big = [];
        for (var _k = 0; _k < array_length(seats); _k++) if (!seats[_k].kid) array_push(_big, _k);
        _big = array_shuffle(_big);
        cards.t = 130;
        for (var _k = 0; _k < 3; _k++) { cards.seats[_k] = _big[_k mod array_length(_big)]; cards.text[_k] = choose("10", "10", "9.9", "9.5"); }
        xmas_sfx("jingle");
    };

    // ---------- The tongue ----------

    static tongue = function(_p, _in, _free)
    {
        var _o = snakes[1 - _p.pid];
        if (_p.tow_t > 0)
        {
            var _g = _o.segs[SKATE_KNOT];
            _p.tow_t++;
            _p.tip_x = lerp(_p.tip_x, _g[0], 0.5);
            _p.tip_y = lerp(_p.tip_y, _g[1], 0.5);
            if (!_free || _o.state == "out" || _o.knock_t > 0 || point_distance(_p.x, _p.y, _g[0], _g[1]) > 190) { let_go(_p); return; }
            if (_p.tow_t == SKATE_WRAP)
            {
                // Wound round it: now it pulls. The other snake swings round on the side where it is, or where there's more room.
                var _a = spot(_p.x, _p.y), _b = spot(_g[0], _g[1]);
                _p.tow_a = ahead(_a.p, _b.p);
                _p.tow_r = _b.r - _a.r;
                _p.tow_side = (abs(_p.tow_r) > 14) ? sign(_p.tow_r) : ((_a.r < SKATE_MID) ? 1 : -1);
                _o.state = "held";
                _o.boost_t = 0;
                _o.lick_t = 0;
                _o.z = 0;
                _o.vz = 0;
                sound("whip");
            }
            // Behind it, it's dragged along until Tongue is let go, or the tongue is tired.
            if (_p.tow_t > SKATE_WRAP + SKATE_SWING + 14 && (!_in.tongue_held || _p.tow_t > SKATE_TOW)) let_go(_p);
            return;
        }
        if (_p.lick_t == 0)
        {
            if (!_in.tongue || !_free || _p.lick_cd > 0 || _o.tow_t > 0) return;
            // It aims by itself at the nearest part of the other snake, if that is about in front.
            _p.lick_t = 1;
            _p.lick_a = _p.h;
            _p.lick_far = SKATE_REACH;
            var _best = SKATE_REACH + 40;
            for (var _k = 0; _k < array_length(_o.segs); _k++)
            {
                var _g = _o.segs[_k], _d = point_distance(_p.x, _p.y, _g[0], _g[1]), _to = darctan2(_g[1] - _p.y, _g[0] - _p.x);
                if (_o.state != "skate" || _d >= _best || abs(angle_difference(_to, _p.h)) > 65) continue;
                _best = _d;
                _p.lick_a = _to;
            }
            sound("tongue");
        }
        _p.lick_t++;
        var _far = _p.lick_far * ((_p.lick_t <= SKATE_LICK) ? _p.lick_t / SKATE_LICK : max(0, 1 - (_p.lick_t - SKATE_LICK) / 7));
        _p.tip_x = _p.x + dcos(_p.lick_a) * _far;
        _p.tip_y = _p.y + dsin(_p.lick_a) * _far;
        if (_p.lick_t > SKATE_LICK + 7) { _p.lick_t = 0; _p.lick_cd = 70; return; }
        for (var _i = array_length(mugs) - 1; _i >= 0; _i--)
        {
            var _h = mugs[_i];
            if (_h.fly > 0 || point_distance(_p.tip_x, _p.tip_y, _h.x, _h.y) > 30) continue;
            array_delete(mugs, _i, 1);
            drink(_p);
            _p.lick_t = max(_p.lick_t, SKATE_LICK);
        }
        if (_p.lick_t > SKATE_LICK || _o.state != "skate" || _o.safe_t > 0 || _o.z > 13) return;
        var _hit = point_distance(_p.tip_x, _p.tip_y, _o.x, _o.y) < 18;
        for (var _k = 0; _k < 5; _k++) if (point_distance(_p.tip_x, _p.tip_y, _o.segs[_k][0], _o.segs[_k][1]) < 18) _hit = true;
        if (!_hit || ahead(_p.p, spot(_o.segs[SKATE_KNOT][0], _o.segs[SKATE_KNOT][1]).p) < 0) return;
        _p.lick_t = 0;
        _p.tow_t = 1;
        _p.tears = 0;
        _o.boost_t = 0;
        _o.lick_t = 0;
        sound("slurp");
        sound("squelch");
        cheer[_p.who] = max(cheer[_p.who], 60);
        _p.note_t = 0;              // (nothing may hide it)
        tell(_o, "MY TAIL!", make_colour_rgb(255, 170, 120), 45);
    };

    /// Snake _p lets the other one go (if it holds it), and its tongue goes back in.
    static let_go = function(_p)
    {
        if (_p.tow_t <= 0) return;
        var _o = snakes[1 - _p.pid];
        _p.tow_t = 0;
        _p.lick_cd = 220;
        _p.lick_t = SKATE_LICK;
        _p.lick_a = darctan2(_p.tip_y - _p.y, _p.tip_x - _p.x);
        _p.lick_far = point_distance(_p.x, _p.y, _p.tip_x, _p.tip_y);
        sound("snap");
        _o.safe_t = max(_o.safe_t, 50);
        if (_o.state != "held") return;
        // It slides on, turning round to where it wants to go.
        _o.state = "skate";
        _o.h = spot(_o.x, _o.y).ang;
        _o.vx = _p.vx * 0.8;
        _o.vy = _p.vy * 0.8;
        _o.pace = 2.2;
        _o.knock_t = 16;
        _o.old_x = _o.x;
        _o.old_y = _o.y;
    };

    /// Snake _p, held by a tongue, tears at it.
    static tear = function(_p)
    {
        var _o = snakes[1 - _p.pid];
        spray(_p.segs[SKATE_KNOT][0], _p.segs[SKATE_KNOT][1], 4, make_colour_rgb(255, 150, 180), 2, 10);
        sound("whip");
        if (++_o.tears < SKATE_TEAR) return;
        tell(_p, "FREE!", make_colour_rgb(160, 255, 140));
        let_go(_o);
    };

    /// One step of snake _p on the other one's tongue: pulled by its tail, past that one and round behind it, and along.
    /// Its head comes last.
    static hauled = function(_p, _in)
    {
        var _o = snakes[1 - _p.pid], _n = _o.tow_t - SKATE_WRAP, _q = clamp(_n / SKATE_SWING, 0, 1), _at = spot(_o.x, _o.y);
        _q = _q * _q * (3 - 2 * _q);
        var _a = lerp(_o.tow_a, -82, _q), _r = _at.r + lerp(_o.tow_r, 10 * dsin(_n * 5), _q) + _o.tow_side * 34 * dsin(180 * _q);
        var _to = place(_at.p + _a, clamp(_r, SKATE_WALL_IN + 22, SKATE_WALL_OUT - 22)), _s = _p.segs, _k = _s[SKATE_KNOT];
        _k[@ 0] = _to[0];
        _k[@ 1] = _to[1];
        for (var _i = SKATE_KNOT - 1; _i >= 0; _i--) rope(_s[_i], _s[_i + 1][0], _s[_i + 1][1]);
        for (var _i = SKATE_KNOT + 1; _i < array_length(_s); _i++) rope(_s[_i], _s[_i - 1][0], _s[_i - 1][1]);
        var _head = [_p.x, _p.y, 0];
        rope(_head, _s[0][0], _s[0][1]);
        _p.vx = _head[0] - _p.x;
        _p.vy = _head[1] - _p.y;
        _p.x = _head[0];
        _p.y = _head[1];
        _p.z = 0;
        _p.h = darctan2(_p.y - _s[0][1], _p.x - _s[0][0]);
        if (abs(_p.x - _s[0][0]) > 3) _p.face = sign(_p.x - _s[0][0]);
        if (t mod 3 == 0) spray(_p.x, _p.y, 2, make_colour_rgb(214, 236, 255), 1.8);
        track(_p);
        // (Dragged over a hole it falls in, and a pile stops it.)
        if (_n > SKATE_SWING && dangers(_p)) return;
        if (_in.jump_pressed) tear(_p);
    };

    /// The part _s of a body, on a rope 13 long from (_x, _y).
    static rope = function(_s, _x, _y)
    {
        var _d = point_distance(_x, _y, _s[0], _s[1]);
        if (_d > 13)
        {
            _s[@ 0] = _x + (_s[0] - _x) / _d * 13;
            _s[@ 1] = _y + (_s[1] - _y) / _d * 13;
        }
        _s[@ 2] *= 0.6;
    };

    // ---------- Cocoa, and the ice machine ----------

    static move_mugs = function()
    {
        if (--cocoa_t <= 0) { cocoa_t = round(rules.cocoa * random_range(0.7, 1.3)); toss(); }
        for (var _i = array_length(mugs) - 1; _i >= 0; _i--)
        {
            var _h = mugs[_i];
            if (_h.fly > 0)
            {
                if (--_h.fly == 0) { spray(_h.x, _h.y, 8); sound("rebound"); }
                continue;
            }
            _h.age++;
            if (_h.age > 1500) { spray(_h.x, _h.y, 8); array_delete(mugs, _i, 1); continue; }
            // Under the machine's wheels.
            if (wild() && point_distance(_h.x, _h.y, machine.x, machine.y) < 32) { spray(_h.x, _h.y, 14, make_colour_rgb(255, 200, 110), 3, 8); sound("smash"); array_delete(mugs, _i, 1); continue; }
            // Any part of a snake can take it.
            for (var _k = 0; _k < 2; _k++)
            {
                var _p = snakes[_k];
                if (_p.state != "skate") continue;
                var _touch = point_distance(_p.x, _p.y, _h.x, _h.y) < 36;
                for (var _n = 0; _n < array_length(_p.segs); _n++) if (point_distance(_p.segs[_n][0], _p.segs[_n][1], _h.x, _h.y) < 28) _touch = true;
                if (!_touch) continue;
                drink(_p);
                array_delete(mugs, _i, 1);
                break;
            }
        }
    };

    /// A penguin throws a mug of cocoa onto the ice, ahead of the last snake, where there's room.
    static toss = function()
    {
        repeat (12)
        {
            var _last = snakes[1 - leader()], _ok = true;
            var _to = place(_last.p + random_range(420, 900), random_range(SKATE_IN + 24, SKATE_OUT - 24)), _p = spot(_to[0], _to[1]).p;
            if (abs(ahead(_p, 0)) < 130) continue;          // (not on the line)
            for (var _i = 0; _i < 2; _i++) { var _far = ahead(snakes[_i].p, _p); if (_far > -60 && _far < 400) _ok = false; }
            for (var _i = 0; _i < array_length(mugs); _i++) if (point_distance(_to[0], _to[1], mugs[_i].x, mugs[_i].y) < 110) _ok = false;
            for (var _i = 0; _i < array_length(holes); _i++) if (point_distance(_to[0], _to[1], holes[_i].x, holes[_i].y) < 110) _ok = false;
            for (var _i = 0; _i < array_length(balls); _i++) if (point_distance(_to[0], _to[1], balls[_i].to_x, balls[_i].to_y) < 70) _ok = false;
            if (!_ok) continue;
            array_push(mugs, { x: _to[0], y: _to[1], fly: 75, from: irandom(array_length(seats) - 1), age: 0 });
            sound("throw_");
            return;
        }
    };

    static drink = function(_p)
    {
        _p.boost_t = SKATE_COCOA;
        xmas_sfx("got_gust");
        sound("gulp");
        tell(_p, "HOT COCOA!", make_colour_rgb(255, 200, 110), 60);
        spray(_p.x, _p.y, 14, make_colour_rgb(255, 200, 110), 2.6, 12);
    };

    // ---------- The carousel, and its Christmas balls ----------

    /// It turns, the way the snakes go; before it throws it spins faster and faster.
    static move_carousel = function()
    {
        var _f = fair;
        _f.spin = approach(_f.spin, (_f.wind > 0) ? 6.5 : 1.1, (_f.wind > 0) ? 0.12 : 0.05);
        _f.turn = (_f.turn + _f.spin) mod 360;
        for (var _i = 0; _i < 4; _i++) _f.grown[_i] = min(1, _f.grown[_i] + 1 / 90);
        // (A snake behind its roof can still be seen.)
        var _hid = false;
        for (var _i = 0; _i < 2; _i++) { var _a = at(snakes[_i].x, snakes[_i].y); if (snakes[_i].y < 0 && abs(_a[0] - 480) < 92 && _a[1] > 206) _hid = true; }
        _f.show = approach(_f.show, _hid ? 0.4 : 1, 0.06);
        if (phase != "go" || winner >= 0) { _f.wind = 0; return; }
        if (_f.wind <= 0)
        {
            if (--_f.t > 0) return;
            // The longer the race, the more balls.
            _f.wind = SKATE_WIND;
            _f.left = min(rules.most, 1 + (lap_of(snakes[leader()]) - 1) div 3);
            xmas_sfx("jingle");
            return;
        }
        _f.wind--;
        if (_f.wind <= 32 && _f.wind mod 16 == 0 && _f.left > 0) { _f.left--; throw_ball(); }
        if (_f.wind <= 0) _f.t = round(rules.balls * random_range(0.7, 1.3));
    };

    /// Where ball _i of the carousel hangs, on the rink: [x, y, z].
    static ball_at = function(_i)
    {
        var _a = _i * 90 + 45 - fair.turn;
        return [dcos(_a) * 80 * size, dsin(_a) * 32 * size, 40 * size];
    };

    /// The carousel lets go of a ball. About every other one comes down where a snake will be if it just skates on.
    static throw_ball = function()
    {
        repeat (14)
        {
            var _s = snakes[irandom(1)], _aim = _s.state == "skate" && irandom(1) == 0, _r = random_range(SKATE_IN + 26, SKATE_OUT - 26);
            if (_aim) _r = clamp(spot(_s.x, _s.y).r + random_range(-14, 14), SKATE_IN + 24, SKATE_OUT - 24);
            var _to = place(_aim ? _s.p + _s.pace * SKATE_BALL_FLY * SKATE_MID / _r : random(SKATE_LAP), _r), _p = spot(_to[0], _to[1]).p, _ok = abs(ahead(_p, 0)) > 90;      // (not on the line)
            for (var _i = 0; _i < array_length(balls); _i++) if (point_distance(_to[0], _to[1], balls[_i].to_x, balls[_i].to_y) < 90) _ok = false;
            for (var _i = 0; _i < array_length(holes); _i++) if (point_distance(_to[0], _to[1], holes[_i].x, holes[_i].y) < SKATE_HOLE + 40) _ok = false;
            for (var _i = 0; _i < array_length(mugs); _i++) if (point_distance(_to[0], _to[1], mugs[_i].x, mugs[_i].y) < 50) _ok = false;
            if (!_ok) continue;
            // The one that hangs nearest to there.
            var _best = -1, _near = 100000;
            for (var _i = 0; _i < 4; _i++)
            {
                var _b = ball_at(_i), _d = point_distance(_b[0], _b[1], _to[0], _to[1]);
                if (fair.grown[_i] < 1 || _d >= _near) continue;
                _best = _i;
                _near = _d;
            }
            if (_best < 0) return;
            var _from = ball_at(_best);
            fair.grown[_best] = 0;
            array_push(balls, { x: _from[0], y: _from[1], z: _from[2], from_x: _from[0], from_y: _from[1], from_z: _from[2], to_x: _to[0], to_y: _to[1], fly: 0, look: _best, age: 0 });
            sound("throw_");
            xmas_sfx("whizz");
            return;
        }
    };

    static move_balls = function()
    {
        for (var _i = array_length(balls) - 1; _i >= 0; _i--)
        {
            var _b = balls[_i];
            if (_b.fly < SKATE_BALL_FLY)
            {
                _b.fly++;
                var _q = _b.fly / SKATE_BALL_FLY;
                _b.x = lerp(_b.from_x, _b.to_x, _q);
                _b.y = lerp(_b.from_y, _b.to_y, _q);
                _b.z = lerp(_b.from_z, SKATE_BALL, _q) + dsin(180 * _q) * SKATE_BALL_HIGH;
                if (_q > 0.3 && winner < 0 && ball_hits(_b)) { smash_ball(_b); array_delete(balls, _i, 1); continue; }
                if (_b.fly < SKATE_BALL_FLY) continue;
                shake = max(shake, 5);
                sound("rebound");
                sound("bonk");
                spray(_b.x, _b.y, 16, c_white, 3);
                continue;
            }
            // It lies there: a snake's head breaks it, and so do the machine and a snake that is dragged over it.
            if (++_b.age > SKATE_BALL_STAY) { spray(_b.x, _b.y, 12, ball_colour(_b.look), 2.4, SKATE_BALL); xmas_sfx("glass"); array_delete(balls, _i, 1); continue; }
            var _gone = wild() && point_distance(_b.x, _b.y, machine.x, machine.y) < SKATE_BALL + 16;
            for (var _k = 0; _k < 2; _k++)
            {
                var _p = snakes[_k];
                if (_gone || winner >= 0 || _p.state == "out" || _p.z > SKATE_BALL_LEAP || point_distance(_p.x, _p.y, _b.x, _b.y) > SKATE_BALL + 11) continue;
                _gone = true;
                if (_p.state != "skate" || _p.safe_t > 0) continue;
                sound("bonk");
                fling(_p, 0, 0, 0, 34);
                _p.pace = 1.4;
                tell(_p, choose("OOPS!", "CRASH!", "FRAGILE!"), make_colour_rgb(255, 170, 120), 50);
            }
            if (_gone) { smash_ball(_b); array_delete(balls, _i, 1); }
        }
    };

    /// Ball _b, still in the air, hits a snake, any part of it: down that one goes. True if so.
    static ball_hits = function(_b)
    {
        for (var _k = 0; _k < 2; _k++)
        {
            var _p = snakes[_k];
            if (_p.state == "out" || _p.safe_t > 0) continue;
            var _hit = point_distance(_p.x, _p.y, _b.x, _b.y) < SKATE_BALL + 12 && _b.z - SKATE_BALL < _p.z + 26;
            for (var _n = 0; _n < array_length(_p.segs); _n++) { var _s = _p.segs[_n]; if (point_distance(_s[0], _s[1], _b.x, _b.y) < SKATE_BALL + 6 && _b.z - SKATE_BALL < _s[2] + 16) _hit = true; }
            if (!_hit) continue;
            var _sp = spot(_p.x, _p.y), _to = place(_sp.p + 22, clamp(_sp.r, SKATE_WALL_IN + 20, SKATE_WALL_OUT - 20));
            go_out(_p, "down", _to[0], _to[1]);
            cheer[snakes[1 - _k].who] = max(cheer[snakes[1 - _k].who], 60);
            return true;
        }
        return false;
    };

    static ball_colour = function(_look)
    {
        static _cols = [make_colour_rgb(255, 80, 96), make_colour_rgb(70, 210, 120), make_colour_rgb(90, 160, 255), make_colour_rgb(200, 110, 255)];
        return _cols[_look];
    };

    /// Ball _b breaks.
    static smash_ball = function(_b)
    {
        spray(_b.x, _b.y, 22, ball_colour(_b.look), 4.2, _b.z);
        spray(_b.x, _b.y, 10, make_colour_rgb(255, 226, 120), 3.4, _b.z);
        spray(_b.x, _b.y, 8, c_white, 3, _b.z);
        shake = max(shake, 6);
        sound("smash");
        xmas_sfx("glass");
    };

    /// True where the ice machine has just been.
    static on_shine = function(_x, _y)
    {
        for (var _i = 0; _i < array_length(shine); _i++) if (point_distance(_x, _y, shine[_i].x, shine[_i].y) < 32) return true;
        return false;
    };

    /// True while the ice machine is on the ice on its own.
    static wild = function() { return machine.state == "amok" || machine.state == "leave" || machine.state == "out"; };

    /// How high something leaps over a hole or a pile near (_x, _y).
    static leap = function(_x, _y)
    {
        var _z = 0;
        for (var _i = 0; _i < array_length(holes); _i++) _z = max(_z, 24 * dsin(90 * clamp(1 - (point_distance(_x, _y, holes[_i].x, holes[_i].y) - 14) / 44, 0, 1)));
        for (var _i = 0; _i < array_length(piles); _i++) _z = max(_z, 30 * dsin(90 * clamp(1 - (point_distance(_x, _y, piles[_i].x, piles[_i].y) - 14) / 44, 0, 1)));
        return _z;
    };

    /// The ice machine: pushed in through the gate it tears itself away, runs amok, and in the end finds the gate again.
    static move_machine = function()
    {
        var _m = machine;
        move_man();
        if (_m.state == "off")
        {
            if (rules.machine == 0 || winner >= 0 || lap_of(snakes[leader()]) < rules.machine) return;
            _m.state = "in";
            _m.t = 0;
            man.on = true;
            xmas_sfx("jingle");
        }
        if (_m.state == "done") return;
        _m.t++;
        var _gate = place(SKATE_GATE, 0), _ox = _m.x;
        if (_m.state == "in")
        {
            _m.x = _gate[0];
            _m.y = -(SKATE_WALL_OUT + 52) + _m.t * 1.5;
            _m.dir = 90;
            _m.face = 1;
            if (_m.y < -(SKATE_OUT - 18)) return;
            // Off it goes.
            _m.state = "amok";
            _m.t = 0;
            _m.dir = choose(40, 140);
            _m.pace = 2;
            man.note = "HEY! COME BACK!";
            man.note_t = 100;
            xmas_sfx("whizz");
            sound("rattle");
            return;
        }
        _m.pace = approach(_m.pace, SKATE_MACHINE, 0.12);
        var _sp = spot(_m.x, _m.y);
        if (_m.state == "amok")
        {
            // It swerves this way and that.
            if (--_m.turn_t <= 0) { _m.turn_t = irandom_range(18, 60); _m.turn = random_range(-3.4, 3.4); }
            _m.dir += _m.turn + dsin(_m.t * 11) * 1.6;
            if (_m.t > rules.amok) _m.state = "leave";
        }
        else if (_m.state == "leave")
        {
            var _way = ahead(_sp.p, SKATE_GATE), _to = place(_sp.p + sign(_way) * 60, SKATE_MID);
            if (abs(_way) < 24) { _m.state = "out"; }
            else _m.dir += clamp(angle_difference(darctan2(_to[1] - _m.y, _to[0] - _m.x), _m.dir), -5, 5);
        }
        else
        {
            _m.dir += clamp(angle_difference(darctan2(-(SKATE_WALL_OUT + 90) - _m.y, _gate[0] - _m.x), _m.dir), -14, 14);
            if (_m.y < -(SKATE_WALL_OUT + 45)) { _m.state = "done"; return; }
        }
        _m.x += dcos(_m.dir) * _m.pace;
        _m.y += dsin(_m.dir) * _m.pace;
        _m.z = (_m.state == "amok") ? 0 : leap(_m.x, _m.y);
        if (abs(_m.x - _ox) > 0.7) _m.face = sign(_m.x - _ox);
        if (_m.state == "amok")
        {
            // Off the boards, the piles and the holes it bounces.
            _sp = spot(_m.x, _m.y);
            var _low = SKATE_WALL_IN + 20, _high = SKATE_WALL_OUT - 20;
            if (_sp.r < _low || _sp.r > _high)
            {
                var _q = place(_sp.p, clamp(_sp.r, _low, _high)), _side = (_sp.r > _high) ? -1 : 1;
                _m.x = _q[0];
                _m.y = _q[1];
                rebound(-dsin(_sp.ang) * _side, dcos(_sp.ang) * _side);
            }
            for (var _k = 0; _k < 2; _k++)
            {
                var _all = (_k == 0) ? piles : holes;
                for (var _i = 0; _i < array_length(_all); _i++)
                {
                    var _h = _all[_i], _d = point_distance(_h.x, _h.y, _m.x, _m.y);
                    if (_d < 44 && _d > 0) rebound((_m.x - _h.x) / _d, (_m.y - _h.y) / _d);
                }
            }
        }
        _sp = spot(_m.x, _m.y);
        if (t mod 5 == 0 && !dusty(_sp.r) && _m.z < 4) array_push(shine, { x: _m.x, y: _m.y, life: 420 });
        if (t mod 4 == 0) spray(_m.x - dcos(_m.dir) * 20, _m.y - dsin(_m.dir) * 20, 1, choose(c_white, make_colour_rgb(150, 150, 180)), 1.8, 16);
        // It rubs out the scratches.
        var _a = at(_m.x, _m.y);
        for (var _i = array_length(marks) - 1; _i >= 0; _i--) if (point_distance(marks[_i].x2, marks[_i].y2, _a[0], _a[1]) < 20) array_delete(marks, _i, 1);
        if (winner >= 0) return;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _d = point_distance(_m.x, _m.y, _p.x, _p.y);
            if (_p.state == "out" || _p.knock_t > 0 || _p.safe_t > 0 || abs(_p.z - _m.z) > 20 || _d > 32) continue;
            var _dx = (_d < 0.1) ? 0 : (_p.x - _m.x) / _d, _dy = (_d < 0.1) ? 1 : (_p.y - _m.y) / _d;
            fling(_p, _dx, _dy, 3.6, 34);
            _p.safe_t = 70;
            if (_m.state == "amok") rebound(-_dx, -_dy);
            sound("bonk");
            shake = 8;
            spray(_p.x, _p.y, 14, make_colour_rgb(255, 236, 150), 3, 10);
            tell(_p, choose("RUNAWAY!", "MY SCALES!", "WHO LET THAT IN?!"), make_colour_rgb(255, 170, 120), 50);
        }
    };

    /// The ice machine bounces off something; away from that is (_nx, _ny).
    static rebound = function(_nx, _ny)
    {
        var _m = machine, _vx = dcos(_m.dir), _vy = dsin(_m.dir), _in = _vx * _nx + _vy * _ny;
        if (_in >= 0) return;
        _m.dir = darctan2(_vy - 2 * _in * _ny, _vx - 2 * _in * _nx) + random_range(-14, 14);
        _m.turn = 0;
        _m.turn_t = 14;
        sound("clank");
        spray(_m.x, _m.y, 7, make_colour_rgb(255, 230, 120), 2.8, 10);
    };

    /// The penguin after his machine. He runs round the rink (p along it, r from the middle line), leaps over what's in
    /// the way, and now and then lands on his belly.
    static move_man = function()
    {
        var _u = man, _m = machine;
        if (!_u.on) return;
        if (_u.note_t > 0) _u.note_t--;
        var _ox = _u.x;
        if (_m.state == "in" || _m.state == "off")
        {
            _u.x = _m.x - 5;
            _u.y = _m.y - 26;
            _u.p = SKATE_GATE;
            _u.r = -_u.y;
            _u.face = 1;
            return;
        }
        var _home = _m.state == "out" || _m.state == "done", _sp = _home ? undefined : spot(_m.x, _m.y);
        var _far = ahead(_u.p, _home ? SKATE_GATE : _sp.p), _want = clamp(_far * 0.12, -3.7, 3.7);
        if (_u.slip_t > 0) { _u.slip_t--; _want = _u.pace * 0.8; }
        else if (irandom(190) == 0 && abs(_u.pace) > 2) { _u.slip_t = 46; sound("whip"); }
        _u.pace = lerp(_u.pace, _want, 0.06);
        _u.p += _u.pace;
        var _to = _home ? ((abs(_far) < 26) ? SKATE_WALL_OUT + 60 : 190) : clamp(_sp.r, SKATE_WALL_IN + 22, SKATE_WALL_OUT - 22);
        _u.r = approach(_u.r, _to, 1.6);
        if (_u.r > SKATE_WALL_OUT + 40 && _home) { _u.on = false; return; }
        var _q = place(_u.p, _u.r);
        _u.p = ((_u.p mod SKATE_LAP) + SKATE_LAP) mod SKATE_LAP;
        _u.x = _q[0];
        _u.y = _q[1];
        _u.z = leap(_u.x, _u.y);
        if (abs(_u.x - _ox) > 0.4) _u.face = sign(_u.x - _ox);
        if (_u.note_t <= 0 && irandom(150) == 0) { _u.note = choose("STOP!", "BAD MACHINE!", "HEEL!", "SORRY! SORRY!", "WAIT FOR ME!"); _u.note_t = 60; }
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
            // Into the snow beside the inner boards, where everybody can see it.
            var _l = snakes[1 - winner];
            if (end_t >= 20 && _l.state == "skate" && end_t < 150)
            {
                var _to = place(_l.p + 50, SKATE_IN - 18);
                go_out(_l, "snow", _to[0], _to[1]);
                _l.falls--;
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
        if (_p.state == "held") return;          // (pulled the other way round: see hauled)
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
        draw_sprite_ext(spr_xmas_rink, level, 0, 0, SKATE_W / sprite_get_width(spr_xmas_rink), SKATE_H / sprite_get_height(spr_xmas_rink), 0, c_white, 1);
        if (rules.balls > 0) draw_wheel(262, 108);
        draw_sprite_ext(spr_xmas_bigtree, ((t div 30) mod 2 == 0) ? 1 : 0, 356, 187, 0.35, 0.35, 0, c_white, 1);
        draw_crowd();
        draw_strings();
        draw_gate();
        draw_ice();
        for (var _i = 0; _i < 2; _i++) if (snakes[_i].state != "out" && snakes[_i].y < 215 * size && !dusty(spot(snakes[_i].x, snakes[_i].y).r)) draw_mirror(snakes[_i]);      // (not in the snow, nor over the near boards)

        // Everything that stands on the rink, from far to near.
        var _all = [{ y: 0, f: draw_island, a: undefined }];
        for (var _i = 0; _i < 2; _i++) array_push(_all, { y: snakes[_i].y, f: draw_skater, a: snakes[_i] });
        for (var _i = 0; _i < array_length(mugs); _i++) if (mugs[_i].fly <= 0) array_push(_all, { y: mugs[_i].y, f: draw_mug, a: mugs[_i] });
        for (var _i = 0; _i < array_length(piles); _i++) array_push(_all, { y: piles[_i].wall_y + 1, f: draw_pile, a: piles[_i] });
        for (var _i = 0; _i < array_length(balls); _i++) array_push(_all, { y: balls[_i].y, f: draw_ball, a: balls[_i] });
        if (machine.state != "off" && machine.state != "done") array_push(_all, { y: machine.y, f: draw_machine, a: machine });
        if (man.on) array_push(_all, { y: man.y, f: draw_man, a: man });
        array_sort(_all, function(_a, _b) { return sign(_a.y - _b.y); });
        for (var _i = 0; _i < array_length(_all); _i++) { var _f = _all[_i].f; _f(_all[_i].a); }
        for (var _i = 0; _i < 2; _i++) draw_tongue(snakes[_i]);
        draw_sprite_ext(spr_xmas_rinkrail, level, 0, 270, SKATE_W / sprite_get_width(spr_xmas_rinkrail), SKATE_W / sprite_get_width(spr_xmas_rinkrail), 0, c_white, 1);
        for (var _i = 0; _i < array_length(mugs); _i++) if (mugs[_i].fly > 0) draw_flying(mugs[_i]);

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
            body_text(320, 141, "Rink " + string(level + 1) + ": " + rules.name, make_colour_rgb(255, 230, 120), fa_center);
            body_text(320, 226, string(rules.laps) + " laps! " + rules.tip, c_white, fa_center);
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
            draw_sprite_ext(_s.kid ? spr_xmas_chick : spr_xmas_fan, _s.who * 2 + ((_joy || _wave) ? 1 : 0), _s.x, _s.y - max(0, _hop), _s.s, _s.s, _joy ? dsin(t * 7 + _s.odd) * 6 : 0, merge_colour(c_white, make_colour_rgb(150, 140, 220), 0.25), 1);
        }
        for (var _i = 0; _i < array_length(rules.stands); _i++)
        {
            var _st = rules.stands[_i], _y = _st[2] - 36 - (_st[3] - 1) * 23, _n = max(1, round((_st[1] - _st[0]) / 120)), _w = (_st[1] - _st[0] - 30) / _n;
            for (var _k = 0; _k < _n; _k++) xmas_lights(_st[0] + 12 + _k * _w, _y, _st[0] + 12 + (_k + 1) * _w, _y, 5, 9, 2.6);
        }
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
            draw_ellipse(_a[0] - 26 * _a[2], _a[1] - 14 * _a[2], _a[0] + 26 * _a[2], _a[1] + 14 * _a[2], false);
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
        // The thin ice, and what's left of it.
        for (var _i = 0; _i < array_length(holes); _i++)
        {
            var _h = holes[_i], _a = at(_h.x, _h.y), _s = _a[2], _j = (_h.look == 1 && !paused) ? random_range(-1, 1) : 0;
            draw_sprite_ext(spr_xmas_icehole, _h.look, _a[0] + _j, _a[1], 0.44 * _s, 0.43 * _s * _s, 0, c_white, 1);
        }
        // Where a ball comes down: its shadow, in a ring that closes in.
        for (var _i = 0; _i < array_length(balls); _i++)
        {
            var _b = balls[_i];
            if (_b.fly >= SKATE_BALL_FLY) continue;
            var _q = _b.fly / SKATE_BALL_FLY, _a = at(_b.to_x, _b.to_y), _r = SKATE_BALL * lerp(0.5, 1.1, _q) * _a[2], _u = SKATE_BALL * lerp(2.6, 1.2, _q) * _a[2];
            draw_set_colour(make_colour_rgb(24, 20, 80));
            draw_set_alpha(lerp(0.25, 0.5, _q));
            draw_ellipse(_a[0] - _r, _a[1] - _r * 0.45, _a[0] + _r, _a[1] + _r * 0.45, false);
            draw_set_colour(merge_colour(ball_colour(_b.look), c_white, 0.35));
            draw_set_alpha(((t div 5) mod 2 == 0) ? 0.95 : 0.5);
            for (var _k = 0; _k < 5; _k++) draw_ellipse(_a[0] - _u - _k * 0.6, _a[1] - _u * 0.45 - _k * 0.6, _a[0] + _u + _k * 0.6, _a[1] + _u * 0.45 + _k * 0.6, true);
            draw_set_alpha(1);
        }
        // Where something is about to land.
        for (var _i = 0; _i < array_length(mugs); _i++)
        {
            var _h = mugs[_i];
            if (_h.fly <= 0) continue;
            var _a = at(_h.x, _h.y), _r = lerp(24, 12, _h.fly / 75) * _a[2];
            draw_set_colour(make_colour_rgb(30, 30, 90));
            draw_set_alpha(0.35);
            draw_ellipse(_a[0] - _r, _a[1] - _r * 0.45, _a[0] + _r, _a[1] + _r * 0.45, false);
            draw_set_alpha(1);
        }
        draw_set_colour(c_white);
    };

    /// The middle of the rink, and the boards round it: the snowman of the neighbourhood's children, or the carousel.
    static draw_island = function()
    {
        draw_sprite_ext(spr_xmas_rinkisland, level, 180, 185, 2 / 3, 2 / 3, 0, c_white, 1);
        if (rules.balls > 0) draw_carousel(480, 304);
    };

    /// The carousel, the middle of its floor at (_x, _y): the floor, the column, small penguins on reindeer, and the roof with
    /// the balls. The sheet (see carousel in art_src/make_xmas_art.py) has 8 steps of 45 degrees of its turning.
    static draw_carousel = function(_x, _y)
    {
        var _f = fair, _step = floor(_f.turn / 45 * 8) mod 8, _col = _step mod 4, _row = _step div 4, _show = _f.show, _top = _y - 58, _out = 4 * clamp((_f.spin - 1.1) / 5, 0, 1);
        draw_sprite_part_ext(spr_xmas_carousel, 0, _col * 370, 260 + _row * 116, 370, 116, _x - 92.5, _y - 24, 0.5, 0.5, c_white, 1);
        for (var _pass = 0; _pass < 2; _pass++)
        {
            // Behind the column, the column, before it.
            if (_pass == 1) draw_sprite_part_ext(spr_xmas_carousel, 0, _step * 60, 492, 60, 112, _x - 15, _y - 52, 0.5, 0.5, c_white, 1);
            for (var _i = 0; _i < 6; _i++)
            {
                var _a = _i * 60 - _f.turn, _sn = dsin(_a);
                if ((_sn >= 0) != (_pass == 1)) continue;
                var _px = _x + dcos(_a) * 47, _py = _y + _sn * 15, _s = 0.4 + _sn * 0.05, _face = ((_sn >= 0) ? 1 : -1) * max(0.4, abs(_sn)), _lift = 4 + dsin(_f.turn * 2 + _i * 120) * 3;
                draw_set_colour(make_colour_rgb(42, 26, 48));
                draw_line_width(_px, _py, _px, _top + _sn * 11, 3);
                draw_set_colour(make_colour_rgb(255, 216, 90));
                draw_line_width(_px, _py, _px, _top + _sn * 11, 1.6);
                draw_set_colour(c_white);
                draw_sprite_ext(spr_xmas_chick, (_i mod 2) * 2 + ((_f.wind > 0) ? 1 : 0), _px - _face * 4, _py - _lift - 13, _face * 0.42, 0.42, 0, c_white, 1);
                draw_sprite_ext(spr_xmas_littledeer, 0, _px, _py - _lift, _face * _s, _s, 0, c_white, 1);
            }
        }
        // The balls hang from the rim, and swing out as it spins.
        for (var _pass = 0; _pass < 2; _pass++)
        {
            if (_pass == 1) draw_sprite_part_ext(spr_xmas_carousel, 0, _col * 370, _row * 130, 370, 130, _x - 92.5, _top - 42, 0.5, 0.5, c_white, _show);
            for (var _i = 0; _i < 4; _i++)
            {
                var _a = _i * 90 + 45 - _f.turn, _sn = dsin(_a);
                if ((_sn >= 0) != (_pass == 1) || _f.grown[_i] < 0.1) continue;
                var _rx = _x + dcos(_a) * 72, _ry = _top + _sn * 13 + 5, _bx = _rx + dcos(_a) * _out * 2, _by = _ry + 15 - _out;
                draw_set_colour(make_colour_rgb(255, 216, 90));
                draw_line_width(_rx, _ry, _bx, _by - 8, 1.4);
                draw_set_colour(c_white);
                draw_sprite_ext(spr_xmas_bauble, _i, _bx, _by, 0.21 * _f.grown[_i], 0.21 * _f.grown[_i], dcos(_a) * _out * 7, c_white, 1);
            }
        }
    };

    /// The fair's big wheel, its middle at (_x, _y): it turns slowly, and its cabins hang straight.
    static draw_wheel = function(_x, _y)
    {
        static _cols = [make_colour_rgb(226, 40, 60), make_colour_rgb(255, 200, 70), make_colour_rgb(60, 170, 100), make_colour_rgb(70, 130, 230)];
        var _a = obj_game.frame * 0.12;
        draw_sprite_ext(spr_xmas_wheel, 0, _x, _y, 0.5, 0.5, _a, c_white, 1);
        for (var _i = 0; _i < 8; _i++)
        {
            var _px = _x + lengthdir_x(58, _a + _i * 45), _py = _y + lengthdir_y(58, _a + _i * 45);
            draw_set_colour(make_colour_rgb(42, 26, 48));
            draw_roundrect_ext(_px - 7, _py + 1, _px + 7, _py + 13, 5, 5, false);
            draw_set_colour(make_colour_rgb(255, 224, 140));
            draw_rectangle(_px - 5, _py + 4, _px + 5, _py + 8, false);
            draw_set_colour(_cols[_i mod 4]);
            draw_roundrect_ext(_px - 6, _py + 8, _px + 6, _py + 12, 3, 3, false);
            draw_triangle(_px - 7, _py + 3, _px + 7, _py + 3, _px, _py - 3, false);
        }
        draw_set_colour(c_white);
    };

    /// A Christmas ball, in the air or on the ice.
    static draw_ball = function(_b)
    {
        var _q = _b.fly / SKATE_BALL_FLY, _lies = _b.fly >= SKATE_BALL_FLY, _bob = (_lies && _b.age < 24) ? abs(dsin(_b.age * 15)) * (24 - _b.age) * 0.5 : 0;
        var _a = at(_b.x, _b.y, _b.z + _bob), _f = at(_b.x, _b.y), _s = SKATE_BALL / 42 * _a[2] * lerp(0.5, 1, min(1, _q * 1.6));
        if (_lies) draw_shadow(_f[0], _f[1] + 2 * _f[2], (SKATE_BALL + 3) * _f[2], 0.4);
        // (It rolls a little to and fro where it lies, and blinks before it is gone.)
        var _ang = _lies ? 14 * _b.look - 20 + dsin(_b.age * 9) * max(0, 60 - _b.age) * 0.3 : -_q * 540;
        draw_sprite_ext(spr_xmas_bauble, _b.look, _a[0], _a[1], _s, _s, _ang, c_white, (_b.age > SKATE_BALL_STAY - 90 && (t div 5) mod 2 == 0) ? 0.45 : 1);
    };

    /// The gate in the far boards. It's open while the ice machine is about.
    static draw_gate = function()
    {
        if (machine.state != "off" && (machine.state != "done" || man.on)) return;
        var _a = at(-140 * size, -SKATE_WALL_OUT), _b = at(-96 * size, -SKATE_WALL_OUT), _s = _a[2];
        draw_set_colour(make_colour_rgb(42, 26, 48));
        draw_rectangle(_a[0] + 3, _a[1] - 19 * _s, _b[0] - 3, _a[1] - 2 * _s, false);
        for (var _i = 0; _i < 6; _i++)
        {
            draw_set_colour((_i mod 2 == 0) ? make_colour_rgb(42, 165, 82) : c_white);
            draw_rectangle(lerp(_a[0] + 4, _b[0] - 4, _i / 6), _a[1] - 18 * _s, lerp(_a[0] + 4, _b[0] - 4, (_i + 1) / 6), _a[1] - 3 * _s, false);
        }
        draw_set_colour(c_white);
    };

    /// Strings of lights: from lamp to lamp round the rink, up to the top of the neighbourhood's tree, and to the stands.
    static draw_strings = function()
    {
        static _posts = [[-528, -120], [-372, -300], [372, -300], [528, -120]];       // (on the rink)
        var _p = [];
        for (var _i = 0; _i < 4; _i++)
        {
            _p[_i] = at(_posts[_i][0] * size, _posts[_i][1] * size);
            draw_sprite_ext(spr_xmas_lamp, 0, _p[_i][0], _p[_i][1], 0.72, 0.72, 0, c_white, 1);
        }
        draw_set_alpha(1);
        xmas_lights(_p[0][0], _p[0][1] - 60, _p[1][0], _p[1][1] - 60, 6, 13, 2.4);
        xmas_lights(_p[1][0], _p[1][1] - 60, 356, 58, 8, 13, 2.4);
        xmas_lights(356, 58, array_last(rules.stands)[0] + 14, 82, 6, 9, 2.4);
        xmas_lights(_p[2][0], _p[2][1] - 60, _p[3][0], _p[3][1] - 60, 6, 13, 2.4);
    };

    /// Snow over the boards.
    static draw_pile = function(_h)
    {
        var _a = at(_h.wall_x, _h.wall_y);
        draw_sprite_ext(spr_xmas_railsnow, (_h.side > 0) ? 0 : 1, _a[0], _a[1], 0.5 * _a[2] * size * _h.flip, 0.5 * _a[2] * size, _h.tilt, c_white, 1);
    };

    static draw_mug = function(_h)
    {
        var _a = at(_h.x, _h.y), _s = _a[2], _blink = (_h.age > 1380 && (t div 4) mod 2 == 0) ? 0.4 : 1;
        draw_shadow(_a[0], _a[1], 19 * _s);
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.4 + 0.15 * sin(t * 0.12));
        draw_circle_colour(_a[0], _a[1] - 14 * _s, 34 * _s, make_colour_rgb(255, 180, 80), c_black, false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        draw_sprite_ext(spr_xmas_cocoa, 0, _a[0], _a[1] + (2 - abs(sin(t * 0.08)) * 5) * _s, 0.95 * _s, 0.95 * _s, sin(t * 0.08) * 6, c_white, _blink);
    };

    /// A mug on its way from a penguin to the ice.
    static draw_flying = function(_h)
    {
        var _q = 1 - _h.fly / 75, _f = seats[_h.from], _a = at(_h.x, _h.y), _s = lerp(0.6, _a[2], _q);
        draw_sprite_ext(spr_xmas_cocoa, 0, lerp(_f.x, _a[0], _q), lerp(_f.y - 20, _a[1], _q) - dsin(180 * _q) * 70, _s, _s, dsin(_q * 720) * 24, c_white, 1);
    };

    static draw_machine = function(_m)
    {
        var _a = at(_m.x, _m.y, _m.z), _f = at(_m.x, _m.y), _s = _a[2], _mad = wild();
        draw_shadow(_f[0], _f[1] + 4 * _s, 30 * _s);
        draw_sprite_ext(spr_xmas_icemachine, 0, _a[0], _a[1] + (9 - (_mad ? abs(dsin(t * 34)) * 3 : 0)) * _s, _m.face * 0.46 * _s, 0.46 * _s, _mad ? dsin(t * 27) * 7 : 0, c_white, 1);
    };

    /// The penguin that lost it.
    static draw_man = function(_u)
    {
        var _a = at(_u.x, _u.y, _u.z), _f = at(_u.x, _u.y), _s = _a[2];
        draw_shadow(_f[0], _f[1] + 4 * _s, 15 * _s);
        draw_sprite_ext(spr_xmas_penguin, (_u.slip_t > 0) ? 2 : (t div 5) mod 2, _a[0], _a[1] - 13 * _s, _u.face * 0.95 * _s, 0.95 * _s, 0, c_white, 1);
        if (_u.note_t > 0) hud_text(_a[0], _a[1] - 54 * _s, _u.note, 0.42, fa_center, make_colour_rgb(255, 236, 170), min(1, _u.note_t / 12));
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

    /// Snake _p on its skates (or in the snow, or in the lake).
    static draw_skater = function(_p)
    {
        var _out = _p.state == "out" && _p.out_t >= _p.fly && (_p.out_t < _p.fly + _p.stuck || (winner >= 0 && _p.how != "down"));
        if (_out && _p.how == "snow") { draw_stuck(_p); return; }
        if (_out && _p.how == "water") { draw_sunk(_p); return; }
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
        var _far = !_out && (abs(angle_difference(_p.h, -90)) < 70);     // (it goes away from the players: then its head is behind its body)
        if (_far && !_won) draw_head(_p, _sn, _px[0], _py[0], _ps[0], _low, _alpha, _won, _go, _w);
        for (var _k = _n; _k >= 1; _k--)
        {
            var _tail = _k == _n, _s = (1 - _k / (_n + 2) * 0.45 + (_tail ? 0.2 : 0)) * _ps[_k] * SKATE_SIZE;
            if (_k == 4) draw_sprite_ext(spr_xmas_skate, 0, _px[_k] - dsin(t * 9) * 3 * _go * _ps[_k], _py[_k] + 3 * _ps[_k], _p.face * _ps[_k], _ps[_k], 0, c_white, _alpha);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _px[_k], _py[_k] + (sin(_w + _k * 1.1) * 1.6 * _go + _low * 0.5) * _ps[_k], _s, _s * (_p.tuck ? 0.86 : 1), 0, chill(_p), _alpha);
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
        if (_out)
        {
            // It sees stars.
            for (var _k = 0; _k < 5; _k++)
            {
                draw_set_colour(make_colour_rgb(255, 226, 90));
                draw_circle(_px[0] + dcos(t * 7 + _k * 72) * 19 * _ps[0], _py[0] + (dsin(t * 7 + _k * 72) * 6 - 20) * _ps[0], 2.6 * _ps[0], false);
            }
            draw_set_colour(c_white);
        }
        if (_p.note_t <= 0 && winner < 0 && _p.state != "held") hud_text(_px[0], _py[0] - 50 * _ps[0], label(_p.pid), 0.4, fa_center, _sn.colour);
    };

    /// Snake _p's colour: blue with cold after the lake.
    static chill = function(_p) { return merge_colour(c_white, make_colour_rgb(110, 180, 255), min(0.75, _p.cold_t / 120)); };

    static draw_head = function(_p, _sn, _x, _y, _s, _low, _alpha, _won, _go, _w)
    {
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_won || _p.boost_t > 0 || _p.lick_t > 0 || _p.tow_t > 0) _f = 2;
        if (_p.knock_t > 0 || _p.state != "skate" || snakes[1 - _p.pid].tow_t > 0) _f = 3;
        var _wide = _won ? dcos(end_t * 13) : _p.face, _turn = _p.spin;
        if (abs(_wide) < 0.15) _wide = 0.15;
        if (_p.state == "out" && _p.how == "down" && _p.out_t >= _p.fly) { _turn = -78 * _p.face; _y += 7 * _s; }
        else if (_turn == 0 && !_won) _turn = -dsin(_p.h) * 26 * _p.face + sin(_w) * 3 * _go - (_p.tuck ? 8 * _p.face : 0);
        draw_sprite_ext(spr_xmas_skate, 0, _x + dsin(t * 9) * 4 * _go * _s, _y + 5 * _s, _wide * 1.1 * _s, 1.1 * _s, 0, c_white, _alpha);
        draw_sprite_ext(_sn.head, _f, _x, _y + (_low - 5 + sin(_w) * 1.2 * _go) * _s, _wide * _s * SKATE_SIZE, _s * SKATE_SIZE * (_p.tuck ? 0.9 : 1), _turn, chill(_p), _alpha);
    };

    /// Snake _p headfirst in the snow: only its tail looks out, and its hat has come off.
    static draw_stuck = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _a = at(_p.x, _p.y), _s = _a[2], _x = _a[0], _y = _a[1] + 5 * _s;
        for (var _k = 0; _k <= 4; _k++)
        {
            var _sway = sin(t * 0.45 + _k * 0.6) * (_k * 2.2) * _s, _z = (1.1 - _k * 0.09) * _s;
            draw_sprite_ext((_k == 4) ? _sn.tail : _sn.body, 0, _x + _sway, _y - (12 + _k * 9.5) * _s, _z, _z, 0, c_white, 1);
        }
        draw_sprite_ext(spr_xmas_heap, 0, _x, _y + 1 * _s, 0.35 * _s, 0.24 * _s, 0, c_white, 1);
        draw_sprite_ext(spr_xmas_hat, _p.who, _x + 34 * _s, _y - 2 * _s, 0.8 * _s, 0.8 * _s, -14, c_white, 1);
        draw_tap(_p, _x, _y - 86 * _s);
    };

    /// Snake _p in the lake: only its head looks out of the hole, blue and shivering, and its hat floats beside it.
    static draw_sunk = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _a = at(_p.x, _p.y), _s = _a[2], _x = _a[0] + dsin(t * 47) * 1.3 * _s, _y = _a[1], _bob = dsin(t * 5) * 2;
        draw_sprite_ext(_sn.head, 3, _x, _y + (_bob - 9) * _s, _p.face * _s, _s, 0, merge_colour(c_white, make_colour_rgb(110, 180, 255), 0.6), 1);
        draw_set_colour(make_colour_rgb(20, 52, 118));
        draw_ellipse(_x - 21 * _s, _y + 1 * _s, _x + 21 * _s, _y + 15 * _s * _s, false);
        draw_set_colour(make_colour_rgb(150, 204, 250));
        for (var _k = 0; _k < 2; _k++)
        {
            var _r = 15 + ((t * 0.3 + _k * 6) mod 12);
            draw_set_alpha(1 - (_r - 15) / 12);
            draw_ellipse(_x - _r * _s, _y + (6 - _r * 0.4) * _s, _x + _r * _s, _y + (6 + _r * 0.4) * _s, true);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_tap(_p, _x, _y - 62 * _s);
    };

    /// Snake _p's Jump key, blinking: tap it to get out.
    static draw_tap = function(_p, _x, _y)
    {
        if (winner < 0 && _p.note_t <= 0 && (t div 10) mod 2 == 0) hud_text(_x, _y, xmas_first_key(control_set(_p.pid, 2), "jump") + "!", 0.5, fa_center, obj_game.xmas.snakes[_p.who].colour);
    };

    /// The tongue: a pink ribbon over the ice, to its tip or to the snake it holds, and in rings round that one's body.
    static draw_tongue = function(_p)
    {
        if (_p.lick_t <= 0 && _p.tow_t <= 0) return;
        var _o = snakes[1 - _p.pid], _a = at(_p.x, _p.y + 1, _p.z), _b = at(_p.tip_x, _p.tip_y, 4), _w = (_a[2] + _b[2]) / 2;
        _a[0] += _p.face * 15 * _a[2];          // (out of its mouth)
        // (Swinging the other one round it bows out to that side.)
        var _q0 = clamp((_p.tow_t - SKATE_WRAP) / SKATE_SWING, 0, 1), _bow = (_p.tow_t > 0) ? sin(t * 0.9) * 2 - 16 * dsin(90 * _q0) : 0;
        static _dark = make_colour_rgb(140, 10, 40), _pink = make_colour_rgb(255, 90, 130);
        for (var _l = 0; _l < 2; _l++)
        {
            draw_set_colour((_l == 0) ? _dark : _pink);
            var _ox = _a[0], _oy = _a[1];
            for (var _k = 1; _k <= 12; _k++)
            {
                var _q = _k / 12, _x = lerp(_a[0], _b[0], _q), _y = lerp(_a[1], _b[1], _q) + dsin(180 * _q) * _bow * _w;
                draw_line_width(_ox, _oy, _x, _y, (9.2 - _l * 3.4) * _w);
                draw_circle(_x, _y, (4.6 - _l * 1.7) * _w, false);
                _ox = _x;
                _oy = _y;
            }
            if (_p.tow_t <= 0) draw_circle(_b[0], _b[1], (8 - _l * 1.9) * _w, false);
        }
        if (_p.tow_t > 0)
        {
            // Three rings, one after the other, across the body where it holds it.
            var _s = _o.segs, _c1 = at(_s[SKATE_KNOT - 1][0], _s[SKATE_KNOT - 1][1], 0), _c2 = at(_s[SKATE_KNOT][0], _s[SKATE_KNOT][1], 0), _z = _c2[2];
            var _d = max(1, point_distance(_c1[0], _c1[1], _c2[0], _c2[1])), _ux = (_c2[0] - _c1[0]) / _d, _uy = (_c2[1] - _c1[1]) / _d;
            for (var _k = 0; _k < 3; _k++)
            {
                var _up = clamp(_p.tow_t / SKATE_WRAP * 3 - _k, 0, 1);
                if (_up <= 0) break;
                var _mx = _c2[0] + _ux * (_k - 1.4) * 5.4 * _z, _my = _c2[1] + _uy * (_k - 1.4) * 5.4 * _z;
                for (var _l = 0; _l < 2; _l++)
                {
                    draw_set_colour((_l == 0) ? _dark : _pink);
                    var _ox = 0, _oy = 0;
                    for (var _j = 0; _j <= 6; _j++)
                    {
                        // (A bow over the body, from one side of it to the other.)
                        var _g = lerp(-1, 1, _j / 6 * _up), _h = (1 - _g * _g) * 3.4;
                        var _x = _mx + (-_uy * _g * 10.5 + _ux * _h) * _z, _y = _my + (_ux * _g * 10.5 + _uy * _h) * _z;
                        if (_j > 0) draw_line_width(_ox, _oy, _x, _y, (5.8 - _l * 2.4) * _z);
                        draw_circle(_x, _y, (2.9 - _l * 1.2) * _z, false);
                        _ox = _x;
                        _oy = _y;
                    }
                }
            }
            draw_set_colour(c_white);
            if (_o.note_t <= 0) draw_tap(_o, _b[0], _b[1] - 58 * _b[2]);
        }
        draw_set_colour(c_white);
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
        if (!draw_results((winner == 2) ? "A DEAD HEAT!" : obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", (level < array_length(xmas_skate_levels()) - 1) ? "NEXT RINK" : "REMATCH")) return;
        if (over_t > 70) body_text(320, 310, "1 - " + string(array_length(xmas_skate_levels())) + ": choose a rink", make_colour_rgb(190, 210, 255), fa_center);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = snakes[_i], _won = winner == _i || winner == 2;
            draw_result(_i, _p.who, _won, true, _won ? clock(time) : string(max(1, ceil(behind / 20))) + " M BEHIND");
            body_text(210 + _i * 220, 250, (_p.falls == 0) ? "Never fell" : "Fell " + string(_p.falls) + ((_p.falls == 1) ? " time" : " times"), make_colour_rgb(190, 210, 255), fa_center);
        }
    };

    // Where the piles and the thin ice are (here, as place has to be known).
    // piles: x, y (where a snake sticks in it), wall_x, wall_y, wall_r, ang (its middle at the boards, and the way they go
    // there), side (1: on the inner boards, -1: on the outer ones), deep (how far it comes out), tilt and flip (drawn)
    piles = [];
    holes = [];                 // { x, y, look (0 thin, 1 cracked, 2 a hole), who (the snake that cracked it) }
    for (var _i = 0; _i < array_length(rules.piles); _i++)
    {
        var _p0 = rules.piles[_i][0], _side = -rules.piles[_i][1], _r = (_side > 0) ? SKATE_WALL_IN : SKATE_WALL_OUT;
        var _at = place(_p0, _r), _to = place(_p0, _r + ((_side > 0) ? 22 : -6) * size), _a = place(_p0 - 30, _r), _b = place(_p0 + 30, _r);
        _a = at(_a[0], _a[1]);
        _b = at(_b[0], _b[1]);
        array_push(piles,
        {
            x: _to[0], y: _to[1], wall_x: _at[0], wall_y: _at[1], wall_r: _r, ang: _at[2], side: _side, deep: ((_side > 0) ? 41 : 22) * size,
            tilt: (_a[0] < _b[0]) ? point_direction(_a[0], _a[1], _b[0], _b[1]) : point_direction(_b[0], _b[1], _a[0], _a[1]), flip: (_i mod 2) * 2 - 1,
        });
    }
    for (var _i = 0; _i < array_length(rules.holes); _i++)
    {
        var _at = place(rules.holes[_i][0], rules.holes[_i][1]);
        array_push(holes, { x: _at[0], y: _at[1], look: 0, who: 0 });
    }
}
