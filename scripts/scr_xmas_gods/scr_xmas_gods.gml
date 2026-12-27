/// GODS REST YE MERRY: the temple heist of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on one PC, on one
/// screen, each on its own side of a tall column.
///
/// Four gods' heads go round that column, and up and down it: Frost, Holly, Yule and Night. One looks at each snake,
/// one at us, and one is hidden behind. Each has a gem on its forehead. A tongue on the gem of a god that sleeps
/// (its eyes are shut) makes a small diamond jump out, onto one of that snake's platforms; if it's awake, even half,
/// a little magic shield stops the tongue. The god that was hit is turned away, to the back, so the one in front
/// comes to the snake that hit it; and the column goes on turning that way, a quarter at a time.
///
/// A diamond can't be taken in the air, only once it has landed, with the body or the tongue. It's gone after a while.
/// If its platform goes, it falls, and breaks on whatever it lands on, or is lost in the chasm. The first snake with
/// GODS_WIN of them on its Christmas tree wins, and the other one's ledge breaks off.
///
/// At the start there is a floor, and all the gods sleep. Then it falls into the chasm, and that wakes them. Only the ledge
/// in each corner stays, with the tree: there a snake that fell comes back. The platforms come and go. They are the
/// same on both sides, as in a mirror (plats has them once, for both), so neither snake has the better ones.
/// There's always one that can be reached from the ledge, and one near the column (see plats_need).
///
/// A god that is awake breathes its magic at its snake now and then (its gem glows first), and soon if its shield was
/// poked. That does no harm, but blows the snake away from the column, often into the chasm.
///
/// Both snakes get the same thing at the same time: the pepper-mushroom (a long tongue, as in LETTER HISS-TERIA) or
/// the reindeer cookie (jumps that go on for as long as Jump is held, as in BEST SERVED COLD).
///
/// The whole game is one struct, obj_game.xmas.heist (HissGods), played while obj_game's state is "xgods". Like the
/// others, nothing of it is in a room. Things are placed in units of 960 x 540, the whole screen. Where something is on
/// one side is often its d: how far it is from that side's edge of the screen (see from_side).
#macro GODS_W 960
#macro GODS_H 540
#macro GODS_WIN 6               // diamonds that win
#macro GODS_FLOOR 446           // the ledges' y, and the floor's at the start
#macro GODS_HOME 96             // how wide a snake's own ledge is
#macro GODS_NEAR 368            // the nearest a snake gets to the column (d)
#macro GODS_PILLAR 36           // half as wide as the column
#macro GODS_QUAKE 60            // steps the floor shakes before it falls
#macro GODS_LOW 366             // the heads go from here...
#macro GODS_HIGH 172            // ... to here...
#macro GODS_ROUND 600           // ... and back, in so many steps...
#macro GODS_HASTE 0.03          // ... and that much faster with every diamond won
#macro GODS_OUT 56              // the heads are this far from the column's middle...
#macro GODS_GEM_X 34            // ... and their gems this far from the head's middle, sideways...
#macro GODS_GEM_Y 26            // ... and up
#macro GODS_TURN 40             // steps a quarter turn takes
#macro GODS_TURN_EVERY 430      // steps from one turn to the next, if nobody hits a god
#macro GODS_GRIND 45            // how many of these it shakes first
#macro GODS_AWAKE 210           // steps a god stays awake (and up to as many more)
#macro GODS_YAWN 55             // ... its eyes are half shut...
#macro GODS_SLEEP 190           // ... it sleeps (and up to GODS_SLEEP_MORE more)...
#macro GODS_SLEEP_MORE 130
#macro GODS_STIR 45             // ... how many of these it stirs before it wakes
#macro GODS_PATIENCE 430        // a god that looks at a snake yawns, at the latest, once none has slept there for so long
#macro GODS_CAST 230            // steps from one breath of magic to the next on a side (and up to as many more)
#macro GODS_CAST_WARN 48        // ... of which the gem glows before it
#macro GODS_CAST_SPEED 4.2
#macro GODS_BLOWN 32            // steps a snake is blown about by it
#macro GODS_SAFE 90             // steps nothing can blow it away again
#macro GODS_BACK 56             // steps a snake that fell takes to get back
#macro GODS_PLATS 4             // so many platforms on a side
#macro GODS_PLAT_HALF 52        // half as wide as one
#macro GODS_PLAT_POP 18         // steps one takes to come
#macro GODS_PLAT_LIFE 520       // steps it stays (and up to GODS_PLAT_MORE more)...
#macro GODS_PLAT_MORE 340
#macro GODS_PLAT_WARN 85        // ... how many of these it shakes before it falls
#macro GODS_GEM_FLY 52          // steps a diamond is in the air
#macro GODS_GEM_LIFE 420        // steps it lies there
#macro GODS_GEM_FADE 130        // how many of its last steps it blinks
#macro GODS_ITEM_FIRST 420      // steps until the first mushroom or cookie
#macro GODS_ITEM_EVERY 840      // ... and from one to the next
#macro GODS_ITEM_LIFE 540       // steps it stays
#macro GODS_LEAP 660            // steps the reindeer cookie works (the pepper: PEPPER_LONG)

/// Starts a heist (obj_game), from its card or for a rematch.
function xmas_gods_start()
{
    with (obj_game)
    {
        xmas.heist = new HissGods(character);
        state = "xgods";
        xmas_games_music(1.04);
    }
}

function xmas_gods_free() { obj_game.xmas.heist = undefined; }

/// One step of the state "xgods" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_gods_step(_menu, _pause) { xmas_event_step(obj_game.xmas.heist, _menu, _pause, xmas_gods_start, xmas_gods_free); }

/// Draws the heist over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_gods_draw() { obj_game.xmas.heist.draw(); }

/// The colour of the gem and the diamonds of god _god (0 Frost, 1 Holly, 2 Yule, 3 Night).
function xmas_god_colour(_god)
{
    static _cols = [make_colour_rgb(90, 208, 255), make_colour_rgb(92, 232, 112), make_colour_rgb(255, 104, 78), make_colour_rgb(255, 218, 84)];
    return _cols[_god];
}

/// The head of god _god, its middle at (_x, _y), turned by _ang degrees: 0 it looks at us, 90 to the right, -90 to
/// the left, 180 away. _eyes: 0 shut, 1 half shut, 2 open.
/// (What looks sideways is drawn turned only two thirds of the way: more of its face is seen, and its gem.)
function xmas_draw_god(_god, _eyes, _x, _y, _ang, _scale = 1, _col = c_white, _breath = 1)
{
    var _turn = abs(angle_difference(_ang, 0)), _way = (angle_difference(_ang, 0) < 0) ? -1 : 1;
    var _cell = clamp(round(_turn * 2 / 3 / 15), 0, 8);
    draw_sprite_part_ext(spr_xmas_gods, 0, _cell * 128, (_god * 3 + _eyes) * 140, 128, 140, _x - _way * 64 * _scale, _y + 50 * _scale - 132 * _scale * _breath, _way * _scale, _scale * _breath, _col, 1);
}

/// A heist. _first: player 1's snake (0 Peto, 1 Sockee), on the left.
function HissGods(_first) : HissEvent() constructor
{
    play_t = 0;                 // steps since GO
    end_t = 0;                  // steps since somebody won
    shake = 0;
    ride = 0;                   // how far the heads are on their way up and down, in degrees
    head_y = GODS_LOW;
    quarter = 0;                // quarter turns done: god k looks (k + quarter) * 90 degrees to the right of us
    turn_dir = choose(-1, 1);   // the way the column turns: 1, the one in front goes to the right
    turn_t = 0;                 // steps since a turn began (0: it rests)
    turn_wait = GODS_TURN_EVERY;
    gods = [];                  // { state (awake, yawn, sleep, hit), t (steps left of it), shield (steps left), cast (steps since its gem began to glow) }
    for (var _i = 0; _i < 4; _i++) array_push(gods, { state: "sleep", t: 100000, shield: 0, cast: 0 });
    bored = [0, 0];             // steps since a god that slept looked at this side
    cast_wait = [GODS_CAST, GODS_CAST];
    magic = [];                 // what they breathe: { god, x, y, vx, vy, age }
    plats = [];                 // for both sides: { d (its middle), y, age, life, row, col }
    plat_t = 0;
    rubble = [];                // what falls into the chasm: { x, y, vx, vy, ang, turn, tile (of the floor; -1: a platform) }
    things = [];                // diamonds, mushrooms and cookies: { kind, pid (whose side), god, x, y, state (fly, rest, fall, tongue), age, on, ... }
    flying = [];                // diamonds on their way to a tree: { pid, god, x, y, slot, age }
    item_t = GODS_ITEM_FIRST;
    item_next = choose("pepper", "cookie");
    ledge = { y: GODS_FLOOR, d: GODS_HOME / 2, age: 100, life: infinity };      // (the snakes' own ledges, and the floor)
    floor_cols = 11;            // the floor is so many pieces of 32 on each side
    snakes = [];
    for (var _i = 0; _i < 2; _i++)
    {
        var _s = (_i == 0) ? 1 : -1;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : 1 - _first,
            side: _s,                               // the way to the column: 1 right, -1 left
            x: from_side(_i, 58), y: GODS_FLOOR - 12, vx: 0, vy: 0,
            facing: _s, ground: true, coyote: 0, buffer: 0, blink: 0,
            lift: false,                            // going up, with Jump still held (after a cookie)
            tongue_t: 0, tongue_len: 0, tongue_max: WORD_TONGUE,
            poked: false,                           // this tongue has met a gem already
            long_t: 0, high_t: 0,                   // steps left of the pepper and of the cookie
            blown_t: 0, safe_t: 0,
            out_t: 0, out_x: 0, out_y: 0,           // steps until it's back on its ledge, and where it fell
            gone: false,                            // (the loser, at the end)
            gems: [], shown: 0,                     // whose diamonds it has, and how many are on the tree
            glow: 0,                                // the tree's
            segs: [],
            note: "", note_t: 0, note_col: c_white,
        };
        for (var _k = 1; _k <= 5; _k++) array_push(_p.segs, [_p.x - _s * _k * 9, _p.y + 4]);
        array_push(snakes, _p);
    }

    /// The x that is _d from player _pid's side of the screen; and the other way round.
    static from_side = function(_pid, _d) { return (_pid == 0) ? _d : GODS_W - _d; };

    static key_set = function(_p) { return control_set(_p.pid, 2); };
    static controls = function(_p) { return read_controls(_p.pid, 2); };

    static tell = function(_p, _text, _col = c_white, _time = 60) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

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
                for (var _i = 0; _i < 2; _i++) tell(snakes[_i], "GO!", make_colour_rgb(160, 255, 140), 50);
            }
        }
        if (shake > 0) shake--;
        if (phase == "go" && winner < 0)
        {
            play_t++;
            step_floor();
            step_gods();
            step_plats();
            step_magic();
            step_items();
        }
        // (They take turns to go first, so neither has the better chance if both hit a god in the same step.)
        for (var _i = 0; _i < 2; _i++) move(snakes[(_i + t) mod 2]);
        step_things();
        step_rubble();
        for (var _i = array_length(flying) - 1; _i >= 0; _i--)
        {
            var _f = flying[_i];
            if (++_f.age < WORD_FLY) continue;
            var _p = snakes[_f.pid], _at = slot_at(_f.pid, _f.slot);
            _p.shown = max(_p.shown, _f.slot + 1);
            _p.glow = 40;
            puff(_at[0], _at[1], 12, xmas_god_colour(_f.god), 2.4);
            sound("gem");
            array_delete(flying, _i, 1);
        }
        for (var _i = 0; _i < 2; _i++) if (snakes[_i].glow > 0) snakes[_i].glow--;
        if (winner >= 0) step_end();
        move_bits();
    };

    /// True if the floor is still there at _d.
    static floor_at = function(_d)
    {
        var _c = floor((_d - GODS_HOME) / 32);
        return _c >= 0 && _c < floor_cols && play_t < floor_falls(_c);
    };

    /// When piece _c of the floor falls: the ones at the column first.
    static floor_falls = function(_c) { return GODS_QUAKE + (floor_cols - 1 - _c) * 5; };

    static step_floor = function()
    {
        if (play_t > GODS_QUAKE + 60) return;
        if (play_t == 8) { sound("growl"); shake = GODS_QUAKE + 30; }
        if (play_t < GODS_QUAKE && play_t mod 5 == 0) puff(random_range(GODS_HOME, GODS_W - GODS_HOME), GODS_FLOOR, 4, c_white, 2);
        for (var _c = 0; _c < floor_cols; _c++)
        {
            if (play_t != floor_falls(_c)) continue;
            for (var _i = 0; _i < 2; _i++)
            {
                var _x = from_side(_i, GODS_HOME + _c * 32 + 16);
                array_push(rubble, { x: _x, y: GODS_FLOOR, vx: random_range(-0.6, 0.6), vy: 0, ang: 0, turn: random_range(-2, 2), tile: _c mod 2 });
                puff(_x, GODS_FLOOR, 4, c_white, 2.4);
            }
            if (_c mod 3 == 1) sound("smash");
        }
        if (play_t == GODS_QUAKE)
        {
            xmas_sfx("boom");
            // All the gods wake up. They get tired one after another.
            var _ts = array_shuffle([110, 190, 270, 350]);
            for (var _i = 0; _i < 4; _i++) { gods[_i].state = "awake"; gods[_i].t = _ts[_i]; }
        }
    };

    static step_rubble = function()
    {
        for (var _i = array_length(rubble) - 1; _i >= 0; _i--)
        {
            var _r = rubble[_i];
            _r.vy += 0.35;
            _r.x += _r.vx;
            _r.y += _r.vy;
            _r.ang += _r.turn;
            if (_r.y > GODS_H + 60) array_delete(rubble, _i, 1);
        }
    };

    // ---------- The gods ----------

    /// The god that looks at player _pid's side. (Only true while the column rests.)
    static god_of = function(_pid) { return (((_pid == 0) ? 3 : 1) - quarter + 8) mod 4; };

    /// Where the gem of the god on player _pid's side is.
    static gem_x = function(_pid) { return from_side(_pid, GODS_W / 2 - GODS_OUT - GODS_GEM_X); };
    static gem_y = function() { return head_y - GODS_GEM_Y; };

    static asleep = function(_g) { return _g.state == "sleep"; };

    static step_gods = function()
    {
        if (play_t < GODS_QUAKE) return;
        ride += 360 / GODS_ROUND * (1 + GODS_HASTE * (array_length(snakes[0].gems) + array_length(snakes[1].gems)));
        head_y = lerp(GODS_LOW, GODS_HIGH, 0.5 - 0.5 * dcos(ride));

        // Turning.
        if (turn_t > 0)
        {
            if (++turn_t > GODS_TURN)
            {
                turn_t = 0;
                quarter = (quarter + turn_dir + 4) mod 4;
                sound("bonk");
            }
        }
        else
        {
            turn_wait--;
            if (turn_wait == GODS_GRIND) sound("rattle");
            if (turn_wait <= 0) turn(turn_dir);
        }

        for (var _i = 0; _i < 4; _i++)
        {
            var _g = gods[_i];
            if (_g.shield > 0) _g.shield--;
            _g.t--;
            if (_g.state == "sleep" && _g.t == GODS_STIR) { if (_i == god_of(0) || _i == god_of(1)) sound("chat"); }
            if (_g.t > 0 || _g.cast > 0) continue;
            switch (_g.state)
            {
                case "awake": _g.state = "yawn"; _g.t = GODS_YAWN; break;
                case "yawn": _g.state = "sleep"; _g.t = GODS_SLEEP + irandom(GODS_SLEEP_MORE); break;
                default: _g.state = "awake"; _g.t = GODS_AWAKE + irandom(GODS_AWAKE); break;
            }
        }
        if (turn_t > 0) return;

        for (var _i = 0; _i < 2; _i++)
        {
            var _g = gods[god_of(_i)];
            // No snake waits for ever.
            bored[_i] = asleep(_g) ? 0 : bored[_i] + 1;
            if (bored[_i] > GODS_PATIENCE && _g.state == "awake" && _g.cast == 0) { _g.state = "yawn"; _g.t = GODS_YAWN; }

            // A breath of magic. (Not at a snake that isn't there.)
            if (_g.cast > 0)
            {
                if (++_g.cast <= GODS_CAST_WARN) continue;
                _g.cast = 0;
                cast_wait[_i] = GODS_CAST + irandom(GODS_CAST);
                breathe(_i);
            }
            else if (_g.state == "awake" && --cast_wait[_i] <= 0 && snakes[_i].out_t == 0) { _g.cast = 1; sound("charge"); }
        }
    };

    /// The column turns by a quarter: _dir 1, the god in front goes to the right.
    static turn = function(_dir)
    {
        turn_dir = _dir;
        turn_t = 1;
        turn_wait = GODS_TURN_EVERY;
        for (var _i = 0; _i < 4; _i++) gods[_i].cast = 0;
        for (var _i = 0; _i < 2; _i++) cast_wait[_i] = max(cast_wait[_i], 70);
        sound("rebound");
        sound("charge");
    };

    /// Snake _p's tongue and the gem of the god before it.
    static poke = function(_p)
    {
        if (_p.tongue_t == 0 || _p.poked || turn_t > 0 || play_t < GODS_QUAKE) return;
        var _gx = gem_x(_p.pid), _gy = gem_y(), _k = god_of(_p.pid), _g = gods[_k];
        if (!on_tongue(_p, _gx, _gy, 11)) return;
        _p.poked = true;
        if (!asleep(_g))
        {
            // The shield: the tongue bounces off, and the god doesn't like it.
            _g.shield = 28;
            _p.tongue_t = max(_p.tongue_t, 12);
            cast_wait[_p.pid] = min(cast_wait[_p.pid], 20);
            puff(_gx - _p.side * 10, _gy, 10, xmas_god_colour(_k), 2.6);
            sound("guard");
            sound("clank");
            tell(_p, (_g.state == "yawn") ? "NOT YET!" : "IT'S AWAKE!", make_colour_rgb(255, 170, 120), 50);
            return;
        }
        // Hit! The god is turned away, and its diamond jumps out.
        _g.state = "hit";
        _g.t = GODS_AWAKE;
        bored[_p.pid] = 0;
        shake = 12;
        turn((_p.pid == 0) ? -1 : 1);
        drop_gem(_p.pid, _k, _gx, _gy);
        puff(_gx, _gy, 26, xmas_god_colour(_k), 4);
        xmas_sfx("glass");
        sound("boss_hit");
        tell(_p, "BULLSEYE!", make_colour_rgb(160, 255, 140), 50);
    };

    /// The god on player _pid's side breathes its magic at the snake there.
    static breathe = function(_pid)
    {
        var _p = snakes[_pid], _x = from_side(_pid, GODS_W / 2 - GODS_OUT - 44), _y = head_y + 22;
        var _a = point_direction(_x, _y, _p.x, _p.y - 2);
        array_push(magic, { god: god_of(_pid), pid: _pid, x: _x, y: _y, vx: lengthdir_x(GODS_CAST_SPEED, _a), vy: lengthdir_y(GODS_CAST_SPEED, _a), age: 0 });
        sound("throw_");
        sound("hiss");
    };

    static step_magic = function()
    {
        for (var _i = array_length(magic) - 1; _i >= 0; _i--)
        {
            var _m = magic[_i], _p = snakes[_m.pid];
            _m.x += _m.vx;
            _m.y += _m.vy;
            _m.age++;
            if (_m.age mod 3 == 0) puff(_m.x, _m.y, 1, xmas_god_colour(_m.god), 0.8);
            var _hit = _p.out_t == 0 && _p.safe_t == 0 && point_distance(_m.x, _m.y, _p.x, _p.y - 2) < 23;
            if (_hit) blow(_p, _m);
            if (_hit || _m.x < -30 || _m.x > GODS_W + 30 || _m.y < -30 || _m.y > GODS_H + 30) array_delete(magic, _i, 1);
        }
    };

    /// Magic _m blows snake _p away from the column.
    static blow = function(_p, _m)
    {
        static _words = ["BRRR!", "PRICKLY!", "HOT! HOT!", "STARSTRUCK!"];
        _p.vx = -_p.side * 6.4;
        _p.vy = -6.5;
        _p.ground = false;
        _p.lift = false;
        _p.coyote = 0;
        _p.buffer = 0;
        _p.blown_t = GODS_BLOWN;
        _p.safe_t = GODS_SAFE;
        _p.tongue_t = 0;
        _p.tongue_len = 0;
        let_go(_p);
        puff(_m.x, _m.y, 22, xmas_god_colour(_m.god), 3.4);
        sound("hurt");
        tell(_p, _words[_m.god], xmas_god_colour(_m.god), 55);
    };

    // ---------- The platforms ----------

    static holds = function(_l) { return _l.age >= GODS_PLAT_POP && _l.age < _l.life; };
    static shaking = function(_l) { return _l.age > _l.life - GODS_PLAT_WARN; };

    /// The places for them: columns (from the ledge to the pillar) and rows (from the lowest up).
    static plat_d = [172, 312];
    static plat_y = [396, 326, 256, 188];

    /// What the platforms lack, not counting _but: 0, one that a jump from the ledge gets to; 1, one at the column that
    /// isn't too high; -1, nothing.
    static plats_need = function(_but = undefined)
    {
        var _low = false, _near = false;
        for (var _i = 0; _i < array_length(plats); _i++)
        {
            var _l = plats[_i];
            if (_l == _but || shaking(_l)) continue;
            if (_l.col == 0 && _l.row <= 1) _low = true;
            if (_l.col == 1 && _l.row <= 2) _near = true;
        }
        return _low ? (_near ? -1 : 1) : 0;
    };

    static step_plats = function()
    {
        if (play_t < GODS_QUAKE) return;
        for (var _i = array_length(plats) - 1; _i >= 0; _i--)
        {
            var _l = plats[_i];
            _l.age++;
            if (_l.age == GODS_PLAT_POP) sound("ball");
            // (One that is needed stays until there's another.)
            if (_l.age == _l.life - GODS_PLAT_WARN && plats_need(_l) >= 0) { _l.life += 40; plat_t = min(plat_t, 10); }
            if (shaking(_l) && _l.age mod 9 == 0) for (var _k = 0; _k < 2; _k++) puff(from_side(_k, _l.d) + random_range(-46, 46), _l.y + 6, 1, c_white, 1);
            if (_l.age < _l.life) continue;
            array_delete(plats, _i, 1);
            sound("rattle");
            for (var _k = 0; _k < 2; _k++) plat_falls(_k, _l);
        }
        var _n = 0;
        for (var _i = 0; _i < array_length(plats); _i++) if (!shaking(plats[_i])) _n++;
        if (--plat_t > 0 || _n >= GODS_PLATS) return;
        plat_t = (play_t < GODS_QUAKE + 90) ? 9 : 70 + irandom(60);

        // A free place: one that is needed, or any.
        var _need = plats_need(), _free = [];
        for (var _c = 0; _c < 2; _c++) for (var _r = 0; _r < 4; _r++)
        {
            if ((_need == 0 && (_c != 0 || _r > 1)) || (_need == 1 && (_c != 1 || _r > 2))) continue;
            var _taken = false;
            for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].col == _c && plats[_i].row == _r) _taken = true;
            if (!_taken) array_push(_free, [_c, _r]);
        }
        // (All the places for it are taken by ones that shake: soon.)
        if (array_length(_free) == 0) { plat_t = 10; return; }
        var _at = _free[irandom(array_length(_free) - 1)];
        array_push(plats, { d: plat_d[_at[0]] + irandom_range(-9, 9), y: plat_y[_at[1]] + irandom_range(-6, 6), age: 0, life: GODS_PLAT_LIFE + irandom(GODS_PLAT_MORE), col: _at[0], row: _at[1] });
    };

    /// Platform _l on player _pid's side falls into the chasm.
    static plat_falls = function(_pid, _l) { array_push(rubble, { x: from_side(_pid, _l.d), y: _l.y, vx: 0, vy: 0, ang: 0, turn: random_range(-1.4, 1.4), tile: -1 }); };

    /// What a snake or a thing on player _pid's side lands on, on its way down from _from to _to: a platform, or
    /// ledge (its own ledge, or the floor). undefined if nothing. _hw: half as wide as it is.
    static landing = function(_pid, _x, _hw, _from, _to)
    {
        // (At the end the loser has nothing left to stand on.)
        if (winner == 1 - _pid && end_t >= 40) return undefined;
        var _d = from_side(_pid, _x);
        if ((_d - _hw < GODS_HOME || floor_at(_d)) && _from <= GODS_FLOOR + 0.5 && _to >= GODS_FLOOR) return ledge;
        for (var _i = 0; _i < array_length(plats); _i++)
        {
            var _l = plats[_i];
            if (holds(_l) && abs(_d - _l.d) < GODS_PLAT_HALF + _hw && _from <= _l.y + 0.5 && _to >= _l.y) return _l;
        }
        return undefined;
    };

    // ---------- Diamonds, mushrooms and cookies ----------

    /// A platform that something can land on, _time steps from now, and stay for a while; undefined if none.
    static pick_plat = function(_time)
    {
        var _can = [];
        for (var _i = 0; _i < array_length(plats); _i++) if (holds(plats[_i]) && plats[_i].life - plats[_i].age > _time) array_push(_can, plats[_i]);
        return (array_length(_can) > 0) ? _can[irandom(array_length(_can) - 1)] : undefined;
    };

    /// The diamond of god _god jumps out of its gem, to one of the platforms on player _pid's side.
    static drop_gem = function(_pid, _god, _x, _y)
    {
        var _on = pick_plat(GODS_GEM_FLY + 150) ?? ledge;
        var _to = from_side(_pid, _on.d) + irandom_range(-32, 32);
        array_push(things, { kind: "gem", pid: _pid, god: _god, x: _x, y: _y, from_x: _x, from_y: _y, to_x: _to, on: _on, state: "fly", age: 0, vy: 0, pull: 0, life: GODS_GEM_LIFE });
    };

    /// Now and then both sides get the same thing, in the same place.
    static step_items = function()
    {
        if (play_t < GODS_QUAKE || --item_t > 0) return;
        var _on = pick_plat(330);
        if (is_undefined(_on)) { item_t = 20; return; }
        var _off = irandom_range(-28, 28);
        for (var _i = 0; _i < 2; _i++)
        {
            var _x = from_side(_i, _on.d + _off);
            array_push(things, { kind: item_next, pid: _i, god: 0, x: _x, y: _on.y - 10, on: _on, state: "rest", age: 0, vy: 0, pull: 0, life: GODS_ITEM_LIFE });
            puff(_x, _on.y - 14, 14, item_colour(item_next), 2.4);
        }
        sound("spring");
        item_next = (item_next == "pepper") ? "cookie" : "pepper";
        item_t = GODS_ITEM_EVERY;
    };

    static item_colour = function(_kind) { return (_kind == "pepper") ? make_colour_rgb(255, 130, 50) : make_colour_rgb(255, 206, 120); };
    static thing_colour = function(_g) { return (_g.kind == "gem") ? xmas_god_colour(_g.god) : item_colour(_g.kind); };

    static step_things = function()
    {
        for (var _i = array_length(things) - 1; _i >= 0; _i--)
        {
            var _g = things[_i], _gone = false;
            _g.age++;
            switch (_g.state)
            {
                case "fly":
                    var _q = _g.age / GODS_GEM_FLY;
                    _g.x = lerp(_g.from_x, _g.to_x, _q);
                    _g.y = lerp(_g.from_y, _g.on.y - 10, _q) - 4 * 84 * _q * (1 - _q);
                    if (_g.age mod 4 == 0) puff(_g.x, _g.y, 1, thing_colour(_g), 0.6);
                    if (_g.age < GODS_GEM_FLY) break;
                    _g.age = 0;
                    _g.state = "rest";
                    sound("select");
                    puff(_g.x, _g.y + 8, 6, thing_colour(_g), 1.8);
                    break;

                case "rest":
                    if (!holds(_g.on) || (winner == 1 - _g.pid && end_t >= 40)) { _g.state = "fall"; _g.vy = 0; break; }
                    if (_g.age < _g.life || winner >= 0) break;
                    puff(_g.x, _g.y, 12, thing_colour(_g), 1.8);
                    sound("pop");
                    _gone = true;
                    break;

                case "fall":
                    _g.vy = min(_g.vy + 0.32, 9);
                    _g.y += _g.vy;
                    if (_g.y > GODS_H + 20) { _gone = true; break; }
                    if (is_undefined(landing(_g.pid, _g.x, 6, _g.y + 10 - _g.vy, _g.y + 10))) break;
                    // It breaks.
                    puff(_g.x, _g.y + 6, 20, thing_colour(_g), 3.2);
                    if (_g.kind == "gem") xmas_sfx("glass"); else sound("squelch");
                    _gone = true;
                    break;

                case "tongue":
                    var _p = snakes[_g.pid], _mx = mouth_x(_p), _my = _p.y + 6;
                    _g.x = lerp(_g.x, _mx, 0.3);
                    _g.y = lerp(_g.y, _my, 0.3);
                    if (++_g.pull <= 14 && point_distance(_g.x, _g.y, _mx, _my) >= 10) break;
                    take(_p, _g);
                    _gone = true;
                    break;
            }
            if (_gone) array_delete(things, _i, 1);
        }
    };

    /// What snake _p reaches: with its body it has it at once, on its tongue it comes.
    static touch = function(_p)
    {
        for (var _i = array_length(things) - 1; _i >= 0; _i--)
        {
            var _g = things[_i];
            if (_g.pid != _p.pid || _g.state != "rest" || _g.age < 10) continue;
            if (abs(_g.x - _p.x) < PICKUP_X && abs(_g.y - _p.y) < PICKUP_Y) { array_delete(things, _i, 1); take(_p, _g); }
            else if (on_tongue(_p, _g.x, _g.y, 15)) { _g.state = "tongue"; sound("slurp"); }
            if (winner >= 0) return;
        }
    };

    static take = function(_p, _g)
    {
        puff(_g.x, _g.y, 14, thing_colour(_g), 2.6);
        if (_g.kind != "gem")
        {
            sound("oneup");
            if (_g.kind == "pepper") { _p.long_t = PEPPER_LONG; tell(_p, "GIANT TONGUE!", make_colour_rgb(255, 170, 90), 80); }
            else { _p.high_t = GODS_LEAP; tell(_p, "HOLD JUMP TO FLY!", make_colour_rgb(255, 214, 140), 110); }
            return;
        }
        if (winner >= 0) return;
        array_push(flying, { pid: _p.pid, god: _g.god, x: _g.x, y: _g.y, slot: array_length(_p.gems), age: 0 });
        array_push(_p.gems, _g.god);
        sound("gem");
        var _left = GODS_WIN - array_length(_p.gems);
        if (_left > 0) { tell(_p, (_left == 1) ? "ONE MORE!" : string(array_length(_p.gems)) + " OF " + string(GODS_WIN), xmas_god_colour(_g.god), 55); return; }
        winner = _p.pid;
        magic = [];
        for (var _i = 0; _i < 4; _i++) { gods[_i].cast = 0; gods[_i].state = "awake"; }
        for (var _i = 0; _i < 2; _i++) { snakes[_i].tongue_t = 0; snakes[_i].tongue_len = 0; }
        tell(snakes[1 - winner], "UH-OH!", make_colour_rgb(255, 150, 130), 90);
        sound("boss_win");
    };

    /// What's on snake _p's tongue falls down.
    static let_go = function(_p)
    {
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].pid == _p.pid && things[_i].state == "tongue") { things[_i].state = "fall"; things[_i].vy = 0; }
    };

    // ---------- The end: the loser's ledge breaks off ----------

    static step_end = function()
    {
        end_t++;
        var _lose = snakes[1 - winner];
        // (A platform that was just coming comes.)
        for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].age < GODS_PLAT_POP) plats[_i].age++;
        // The gods whirl round.
        if (end_t < 120) { quarter = (quarter + ((end_t mod 10 == 0) ? 1 : 0)) mod 4; turn_t = 0; }
        if (end_t == 6) { shake = 60; sound("growl"); }
        if (end_t < 40 && end_t mod 4 == 0) puff(from_side(_lose.pid, random(GODS_HOME)), GODS_FLOOR, 3, c_white, 2);
        if (end_t == 40)
        {
            xmas_sfx("boom");
            sound("smash");
            for (var _i = 0; _i < array_length(plats); _i++) plat_falls(_lose.pid, plats[_i]);
            for (var _k = 0; _k < 3; _k++) puff(from_side(_lose.pid, 16 + _k * 32), GODS_FLOOR, 14, c_white, 3.6);
        }
        if (end_t > 60 && end_t mod 14 == 0) puff(from_side(winner, random_range(40, 380)), random_range(90, 330), 16, make_colour_hsv(irandom(255), 170, 255), 4);
        if (end_t < 200) return;
        phase = "over";
        xmas_games_won(snakes[winner].who);
    };

    // ---------- The snakes ----------

    static mouth_x = function(_p) { return _p.x + _p.facing * 17; };

    /// How thick snake _p's tongue is (1, or more with the pepper-mushroom).
    static tongue_size = function(_p) { return (_p.tongue_max > WORD_TONGUE) ? PEPPER_THICK : 1; };

    /// True if snake _p's tongue touches something at (_x, _y) that is _r in radius (as in LETTER HISS-TERIA).
    static on_tongue = function(_p, _x, _y, _r)
    {
        if (_p.tongue_t == 0) return false;
        var _mx = mouth_x(_p), _my = _p.y + 6, _k = tongue_size(_p);
        return point_segment_distance(_x, _y, _mx, _my, _mx + _p.facing * (_p.tongue_len + WORD_FORK * _k), _my) < _r + (_k - 1) * 2.5;
    };

    /// How far snake _p's tongue can go: to the face before it, or the column.
    static tongue_room = function(_p)
    {
        if (_p.facing != _p.side) return max(0, from_side(_p.pid, mouth_x(_p)));
        var _off = _p.y + 6 - head_y, _stop = GODS_W / 2 - GODS_PILLAR;
        if (abs(_off) < 46) _stop = GODS_W / 2 - GODS_OUT - 40 * sqrt(1 - sqr(_off / 50));
        return max(0, _stop - from_side(_p.pid, mouth_x(_p)));
    };

    /// One step of snake _p.
    static move = function(_p)
    {
        if (_p.note_t > 0) _p.note_t--;
        if (_p.gone) return;
        var _in = controls(_p);
        var _playing = phase == "go" && winner < 0;
        if (_p.blink > 0) _p.blink--; else if (irandom(180) == 0) _p.blink = 8;

        // It fell: it flies back to its ledge.
        if (_p.out_t > 0)
        {
            _p.out_t--;
            var _q = 1 - _p.out_t / GODS_BACK;
            _q = _q * _q * (3 - 2 * _q);
            _p.x = lerp(_p.out_x, from_side(_p.pid, 58), _q);
            _p.y = lerp(_p.out_y, GODS_FLOOR - 12, _q) - dsin(180 * _q) * 90;
            if (_p.out_t mod 3 == 0) puff(_p.x, _p.y, 2, make_colour_rgb(190, 230, 255), 1.2);
            if (_p.out_t == 0) { _p.safe_t = GODS_SAFE; _p.ground = true; _p.facing = _p.side; _p.vy = 0; sound("bonk"); }
            body(_p);
            return;
        }
        if (_p.safe_t > 0) _p.safe_t--;
        if (_p.blown_t > 0) { _p.blown_t--; _playing = false; }
        if (_p.long_t > 0)
        {
            _p.long_t--;
            if (_p.long_t mod 9 == 0) puff(mouth_x(_p), _p.y + 5, 1, make_colour_rgb(255, 130 + irandom(80), 40), 1);
            if (_p.long_t == 0) sound("snap");
        }
        if (_p.high_t > 0 && --_p.high_t == 0) sound("snap");

        // Running.
        var _dir = _playing ? _in.right - _in.left : 0;
        if (_dir != 0)
        {
            _p.vx = clamp(_p.vx + _dir * 0.35 * (_p.ground ? 1 : 0.7), -3.3, 3.3);
            if (_p.tongue_t == 0) _p.facing = _dir;
        }
        else if (_p.ground && _p.blown_t == 0) _p.vx = approach(_p.vx, 0, 0.4);

        // Jumping, and dropping through a platform.
        var _drop = false;
        if (_p.ground) _p.coyote = 6; else if (_p.coyote > 0) _p.coyote--;
        if (_playing && _in.jump_pressed) _p.buffer = 6; else if (_p.buffer > 0) _p.buffer--;
        if (_p.buffer > 0 && _p.coyote > 0)
        {
            if (_in.down && _p.ground)
            {
                if (_p.y + 12 < GODS_FLOOR - 1) { _drop = true; _p.y += 2; }
            }
            else
            {
                _p.vy = -11.4;
                _p.lift = _p.high_t > 0;
                sound(_p.lift ? "spring" : "jump");
                puff(_p.x, _p.y + 12, _p.lift ? 9 : 4, _p.lift ? item_colour("cookie") : c_white, _p.lift ? 2.2 : 1.4);
            }
            _p.buffer = 0;
            _p.coyote = 0;
        }
        // (After a cookie it goes up for as long as Jump is held, as in BEST SERVED COLD.)
        if (_p.lift)
        {
            if (!_playing || !_in.jump_held || _p.vy >= 0) { _p.lift = false; _p.vy = max(_p.vy, -2); }
            else if (t mod 3 == 0) puff(_p.x, _p.y + 10, 1, item_colour("cookie"), 1);
        }
        else if (_playing && !_in.jump_held && _p.vy < -3) _p.vy *= 0.6;
        // (The winner hops for joy.)
        if (winner == _p.pid && _p.ground) _p.vy = -6;

        // Moving.
        _p.vy = min(_p.vy + (_p.lift ? SNOW_LIFT : 0.45), 9);
        _p.x += _p.vx;
        var _d = from_side(_p.pid, _p.x);
        if (_d < 12 || _d > GODS_NEAR) { _p.x = from_side(_p.pid, clamp(_d, 12, GODS_NEAR)); _p.vx = 0; }
        var _feet = _p.y + 12, _was_air = !_p.ground, _fall = _p.vy;
        _p.y += _p.vy;
        if (_p.y < 18) { _p.y = 18; _p.vy = max(_p.vy, 0); _p.lift = false; }
        _p.ground = false;
        if (_p.vy >= 0 && !_drop)
        {
            var _on = landing(_p.pid, _p.x, 9, _feet, _p.y + 12);
            if (!is_undefined(_on))
            {
                _p.y = _on.y - 12;
                _p.vy = 0;
                _p.ground = true;
                if (_was_air && _fall > 4) puff(_p.x, _on.y, 5, c_white, 1.6);
            }
        }
        if (_p.y > GODS_H + 30) { falls(_p); return; }

        // The tongue: out, a moment there, and back.
        if (_playing && _in.tongue && _p.tongue_t == 0) { _p.tongue_t = 1; _p.poked = false; _p.tongue_max = (_p.long_t > 0) ? PEPPER_REACH : WORD_TONGUE; sound("tongue"); }
        if (_p.tongue_t > 0)
        {
            var _k = ++_p.tongue_t;
            _p.tongue_len = _p.tongue_max * ((_k <= 7) ? _k / 7 : ((_k <= 11) ? 1 : max(0, 1 - (_k - 11) / 8)));
            _p.tongue_len = min(_p.tongue_len, tongue_room(_p));
            if (_k > 19) { _p.tongue_t = 0; _p.tongue_len = 0; }
        }
        if (_playing) { poke(_p); touch(_p); }
        body(_p);
    };

    /// Snake _p fell into the chasm.
    static falls = function(_p)
    {
        let_go(_p);
        _p.tongue_t = 0;
        _p.tongue_len = 0;
        _p.vx = 0;
        _p.vy = 0;
        _p.buffer = 0;
        _p.blown_t = 0;
        _p.lift = false;
        sound("die");
        puff(_p.x, GODS_H - 6, 24, make_colour_rgb(190, 230, 255), 4);
        if (winner == 1 - _p.pid) { _p.gone = true; return; }
        // (What it ate is lost.)
        _p.long_t = 0;
        _p.high_t = 0;
        _p.out_t = GODS_BACK;
        _p.out_x = _p.x;
        _p.out_y = _p.y;
        tell(_p, "WHOOPS!", make_colour_rgb(255, 150, 120), 80);
    };

    /// The body follows like a rope, and lies on the platforms (as update_body in obj_player).
    static body = function(_p)
    {
        var _px = _p.x - _p.facing * 9, _py = _p.y + 5, _n = array_length(_p.segs);
        for (var _i = 0; _i < _n; _i++)
        {
            var _s = _p.segs[_i], _r = (_i == _n - 1) ? 5 : 8;
            _s[@ 1] += 2.2;
            var _on = landing(_p.pid, _s[0], 0, _s[1] + _r - 7, _s[1] + _r);
            if (!is_undefined(_on)) _s[@ 1] = _on.y - _r;
            var _d = point_distance(_px, _py, _s[0], _s[1]);
            if (_d > 11)
            {
                _s[@ 0] = _px + (_s[0] - _px) / _d * 11;
                _s[@ 1] = _py + (_s[1] - _py) / _d * 11;
            }
            _s[@ 0] = clamp(_s[0], 6, GODS_W - 6);
            _px = _s[0];
            _py = _s[1];
        }
    };

    // ---------- Drawing ----------

    static draw = function()
    {
        var _m = matrix_get(matrix_world), _s = 640 / GODS_W, _j = (shake > 0 && !paused) ? min(shake, 30) * 0.07 : 0;
        matrix_set(matrix_world, matrix_multiply(matrix_build(random_range(-_j, _j), random_range(-_j, _j), 0, 0, 0, 0, _s, _s, 1), _m));
        draw_back();
        draw_rubble();
        draw_column();
        for (var _i = 0; _i < 2; _i++) draw_home(_i);
        draw_floor();
        for (var _i = 0; _i < array_length(plats); _i++) for (var _k = 0; _k < 2; _k++) draw_plat(_k, plats[_i]);
        for (var _i = 0; _i < array_length(things); _i++) draw_thing(things[_i]);
        for (var _i = 0; _i < 2; _i++) draw_snake(snakes[_i]);
        for (var _i = 0; _i < array_length(magic); _i++) draw_magic(magic[_i].god, magic[_i].x, magic[_i].y, 1, magic[_i].age * 7);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_mist();
        for (var _i = 0; _i < array_length(flying); _i++)
        {
            var _f = flying[_i], _q = _f.age / WORD_FLY, _to = slot_at(_f.pid, _f.slot);
            _q = _q * _q * (3 - 2 * _q);
            draw_gem(lerp(_f.x, _to[0], _q), lerp(_f.y, _to[1], _q) - dsin(180 * _q) * 50, _f.god, 1 - 0.3 * _q);
        }
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
        matrix_set(matrix_world, _m);
        if (phase == "over") { draw_over(); return; }
        for (var _i = 0; _i < 2; _i++) draw_score(snakes[_i]);
        if (paused) { draw_paused(); return; }
        if (phase == "ready")
        {
            draw_set_colour(c_black);
            draw_set_alpha(0.55);
            draw_roundrect_ext(82, 56, 558, 190, 20, 20, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
            // (Higher than in the other games: the gods sleep below it.)
            var _w = matrix_get(matrix_world);
            matrix_set(matrix_world, matrix_multiply(matrix_build(0, -56, 0, 0, 0, 0, 1, 1, 1), _w));
            draw_ready();
            matrix_set(matrix_world, _w);
            hud_text(320, 66, "GODS REST YE MERRY", 0.55, fa_center, make_colour_rgb(160, 255, 200));
            body_text(320, 170, "Tongue the gem on a god's forehead while it sleeps, and get the diamond!", c_white, fa_center);
        }
        else if (winner >= 0) { if (end_t > 60) xmas_rainbow_text(320, 104, "SLEEP IN HEAVENLY PIECES!", 0.8); }
        else if (play_t > GODS_QUAKE && play_t < GODS_QUAKE + 110) hud_text(320, 60, "THE GODS ARE AWAKE!", 0.8, fa_center, make_colour_rgb(255, 210, 90), min(1, (GODS_QUAKE + 110 - play_t) / 20));
    };

    /// The night over the mountains, with northern lights, and the chasm.
    static draw_back = function()
    {
        var _c1 = make_colour_rgb(10, 10, 40), _c2 = make_colour_rgb(44, 48, 120);
        draw_rectangle_colour(-8, -8, GODS_W + 8, GODS_H + 8, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 70; _i++)
        {
            draw_set_alpha(0.25 + 0.4 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
            draw_circle((_i * 97.3) mod GODS_W, (_i * 53.7) mod 320, (_i mod 7 == 0) ? 1.8 : 1, false);
        }
        draw_set_alpha(1);
        gpu_set_blendmode(bm_add);
        static _auroras = [[90, 70, 0.011, make_colour_rgb(40, 220, 150)], [140, 90, 0.008, make_colour_rgb(60, 130, 240)], [60, 60, 0.014, make_colour_rgb(170, 70, 220)]];
        for (var _k = 0; _k < 3; _k++)
        {
            var _a = _auroras[_k];
            draw_primitive_begin(pr_trianglestrip);
            for (var _x = -10; _x <= GODS_W + 30; _x += 30)
            {
                var _y = _a[0] + sin(_x * _a[2] + t * 0.007 + _k * 2) * 34 + sin(_x * 0.023 - t * 0.01) * 9, _b = 0.16 + 0.1 * sin(_x * 0.017 + t * 0.016 + _k);
                draw_vertex_colour(_x, _y - _a[1], _a[3], 0);
                draw_vertex_colour(_x, _y + 34, _a[3], _b);
            }
            draw_primitive_end();
            draw_primitive_begin(pr_trianglestrip);
            for (var _x = -10; _x <= GODS_W + 30; _x += 30)
            {
                var _y = _a[0] + sin(_x * _a[2] + t * 0.007 + _k * 2) * 34 + sin(_x * 0.023 - t * 0.01) * 9, _b = 0.16 + 0.1 * sin(_x * 0.017 + t * 0.016 + _k);
                draw_vertex_colour(_x, _y + 34, _a[3], _b);
                draw_vertex_colour(_x, _y + 48, _a[3], 0);
            }
            draw_primitive_end();
        }
        gpu_set_blendmode(bm_normal);
        var _dim = make_colour_rgb(92, 100, 160);
        draw_sprite_ext(spr_xmas_bg_far, 0, -30, 236, 1, 1, 0, _dim, 1);
        draw_sprite_ext(spr_xmas_bg_near, 0, -30, 300, 1, 1, 0, _dim, 1);
        // The chasm: darker and darker, with a cold light deep down.
        var _deep = make_colour_rgb(8, 8, 34);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_colour(-8, 372, _deep, 0);
        draw_vertex_colour(GODS_W + 8, 372, _deep, 0);
        draw_vertex_colour(-8, 462, _deep, 1);
        draw_vertex_colour(GODS_W + 8, 462, _deep, 1);
        draw_vertex_colour(-8, GODS_H + 8, _deep, 1);
        draw_vertex_colour(GODS_W + 8, GODS_H + 8, _deep, 1);
        draw_primitive_end();
        // Snow, falling gently.
        draw_set_colour(c_white);
        draw_set_alpha(0.45);
        for (var _i = 0; _i < 44; _i++) draw_circle((_i * 71.9 + sin(t * 0.01 + _i) * 24 + GODS_W) mod GODS_W, (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod GODS_H, 1 + (_i mod 3) * 0.6, false);
        draw_set_alpha(1);
        for (var _k = -1; _k <= 1; _k += 2) xmas_lights(GODS_W / 2 + _k * 500, 52, GODS_W / 2 + _k * 46, 78, 24, 15, 4);
    };

    /// The mist of the chasm, over all that falls into it.
    static draw_mist = function()
    {
        var _c = make_colour_rgb(70, 120, 220);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < 9; _i++)
        {
            var _x = (_i * 131 + t * (0.25 + (_i mod 3) * 0.12)) mod (GODS_W + 300) - 150;
            draw_set_alpha(0.22 + 0.08 * sin(t * 0.02 + _i));
            draw_ellipse_colour(_x - 150, GODS_H - 34 + (_i mod 3) * 8, _x + 150, GODS_H + 40, _c, c_black, false);
        }
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
    };

    /// The column, and the gods round it: the ones further away first.
    static draw_column = function()
    {
        var _mid = GODS_W / 2;
        for (var _y = 76; _y < GODS_H + 20; _y += 64) draw_sprite(spr_xmas_godpillar, 0, _mid, _y);
        draw_sprite(spr_xmas_godtop, 0, _mid, 92);
        draw_sprite_ext(spr_xmas_godring, 0, _mid, head_y + 60, 1.35, 1.15, 0, c_white, 1);
        // (Before a turn it shakes.)
        var _jx = (turn_t == 0 && turn_wait < GODS_GRIND && winner < 0) ? sin(t * 1.9) * 1.6 : 0;
        var _rot = quarter * 90, _all = [];
        if (turn_t > 0) { var _q = turn_t / GODS_TURN; _rot += turn_dir * 90 * _q * _q * (3 - 2 * _q); }
        if (winner >= 0) _rot += (end_t < 120) ? (end_t mod 10) * 9 : 0;
        for (var _k = 0; _k < 4; _k++) array_push(_all, [dcos(_k * 90 + _rot), _k]);
        array_sort(_all, function(_a, _b) { return sign(_a[0] - _b[0]); });
        for (var _i = 0; _i < 4; _i++)
        {
            var _near = _all[_i][0], _k = _all[_i][1], _g = gods[_k], _ang = _k * 90 + _rot;
            var _eyes = asleep(_g) ? 0 : ((_g.state == "yawn") ? 1 : 2), _stir = asleep(_g) && _g.t < GODS_STIR;
            var _x = _mid + dsin(_ang) * GODS_OUT + _jx + (_stir ? sin(t * 1.4) * 1.8 : 0), _y = head_y + ((_g.state == "yawn") ? sin(t * 0.12) * 2 : 0);
            var _light = 178 + 77 * clamp(_near + 1, 0, 1), _col = make_colour_rgb(_light, _light, _light);
            if (_g.state == "hit" && _g.t > GODS_AWAKE - 40 && (t div 4) mod 2 == 0) _col = make_colour_rgb(255, 130, 130);
            xmas_draw_god(_k, _eyes, _x, _y, _ang, 1 + 0.05 * _near, _col, asleep(_g) ? 1 + 0.018 * sin(t * 0.06 + _k) : 1);
            if (_near < -0.3) continue;
            var _way = (abs(_near) > 0.5) ? 0 : sign(dsin(_ang));
            if (asleep(_g)) draw_sleep(_k, _x + _way * 52, _y - 40, _stir);
            if (_way == 0 || turn_t > 0 || winner >= 0 || phase != "go") continue;
            draw_gem_light(_g, _k, (_way < 0) ? 0 : 1);
        }
    };

    /// Zzz over god _k, or ! when it's about to wake.
    static draw_sleep = function(_k, _x, _y, _stir)
    {
        if (_stir) { hud_text(_x, _y - 26 - abs(sin(t * 0.2)) * 5, "!", 0.8, fa_center, make_colour_rgb(255, 220, 90)); return; }
        for (var _i = 0; _i < 3; _i++)
        {
            var _q = ((t * 0.011 + _i / 3 + _k * 0.21) mod 1);
            hud_text(_x + sin(_q * 7 + _k) * 6 + _q * 9, _y - 8 - _q * 40, "Z", 0.28 + _q * 0.34, fa_center, make_colour_rgb(200, 226, 255), dsin(180 * _q));
        }
    };

    /// What can be seen of the gem on player _pid's side: a glow while its god (_g, number _k) sleeps, its shield, or
    /// its magic on the way.
    static draw_gem_light = function(_g, _k, _pid)
    {
        var _x = gem_x(_pid), _y = gem_y(), _out = (_pid == 0) ? -1 : 1, _c = xmas_god_colour(_k);
        if (asleep(_g))
        {
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.55 + 0.3 * sin(t * 0.14));
            draw_circle_colour(_x, _y, 30, _c, c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        if (_g.cast > 0)
        {
            var _q = _g.cast / GODS_CAST_WARN;
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.5 + 0.5 * abs(sin(_g.cast * 0.35)));
            draw_circle_colour(_x, _y, 14 + 26 * _q, _c, c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
            draw_magic(_k, from_side(_pid, GODS_W / 2 - GODS_OUT - 44), head_y + 22, 0.3 + 0.7 * _q, t * 9);
        }
        if (_g.shield > 0)
        {
            // A little curved pane in front of the gem.
            var _q = _g.shield / 28, _r = 25 + (1 - _q) * 5;
            gpu_set_blendmode(bm_add);
            draw_set_alpha(0.6 * _q);
            draw_circle_colour(_x + _out * 4, _y, _r + 8, _c, c_black, false);
            gpu_set_blendmode(bm_normal);
            draw_set_alpha(_q);
            for (var _l = 0; _l < 2; _l++)
            {
                draw_set_colour((_l == 0) ? _c : c_white);
                for (var _a = -65; _a < 65; _a += 13) draw_line_width(_x + _out * dcos(_a) * _r, _y + dsin(_a) * _r, _x + _out * dcos(_a + 13) * _r, _y + dsin(_a + 13) * _r, 7 - _l * 4);
            }
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
    };

    static draw_magic = function(_god, _x, _y, _scale, _ang)
    {
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.7);
        draw_circle_colour(_x, _y, 32 * _scale, xmas_god_colour(_god), c_black, false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        // (An ember burns upwards, the others spin.)
        if (_god == 2) _ang = sin(_ang * 0.05) * 10;
        draw_sprite_general(spr_xmas_godmagic, 0, _god * 40, 0, 40, 40, _x + lengthdir_x(28.3 * _scale, _ang + 135), _y + lengthdir_y(28.3 * _scale, _ang + 135), _scale, _scale, _ang, c_white, c_white, c_white, c_white, 1);
    };

    static draw_rubble = function()
    {
        for (var _i = 0; _i < array_length(rubble); _i++)
        {
            var _r = rubble[_i];
            if (_r.tile < 0) { draw_sprite_ext(spr_xmas_godledge, 0, _r.x, _r.y - 7, 1, 1, _r.ang, c_white, 1); continue; }
            var _ox = _r.x + lengthdir_x(16, _r.ang + 180), _oy = _r.y + lengthdir_y(16, _r.ang + 180);
            draw_sprite_general(spr_xmas_tiles, 0, 32, 0, 32, 32, _ox, _oy, 1, 1, _r.ang, c_white, c_white, c_white, c_white, 1);
            draw_sprite_general(spr_xmas_tiles, 0, 192, 0, 32, 32, _ox + lengthdir_x(32, _r.ang - 90), _oy + lengthdir_y(32, _r.ang - 90), 1, 1, _r.ang, c_white, c_white, c_white, c_white, 1);
        }
    };

    /// The floor of the start, before it falls.
    static draw_floor = function()
    {
        if (play_t > GODS_QUAKE + 60) return;
        for (var _c = 0; _c < floor_cols; _c++)
        {
            if (play_t >= floor_falls(_c)) continue;
            var _j = (play_t > 8) ? sin(play_t * 1.7 + _c * 2) * min(2.4, play_t * 0.04) : 0;
            for (var _i = 0; _i < 2; _i++)
            {
                var _x = from_side(_i, GODS_HOME + _c * 32) - _i * 32;
                draw_sprite_part(spr_xmas_tiles, 0, 32, 0, 32, 32, _x, GODS_FLOOR + _j);
                draw_sprite_part(spr_xmas_tiles, 0, 192, 0, 32, 32, _x, GODS_FLOOR + 32 + _j);
            }
        }
    };

    /// Where diamond number _slot hangs on player _pid's tree. The last one is its star.
    static slot_at = function(_pid, _slot)
    {
        static _spots = [[-32, 32], [32, 32], [0, 38], [-21, 69], [20, 71], [0, 124]];
        var _s = _spots[min(_slot, array_length(_spots) - 1)];
        return [from_side(_pid, 44) + _s[0], GODS_FLOOR - _s[1]];
    };

    /// Player _pid's ledge, with its tree.
    static draw_home = function(_pid)
    {
        var _p = snakes[_pid], _fell = (winner == 1 - _pid && end_t > 40) ? end_t - 40 : 0;
        var _dy = 0.17 * _fell * _fell, _dx = (_fell == 0 && winner == 1 - _pid) ? sin(end_t * 1.8) * 2 : 0;
        if (_dy > 260) return;
        var _x = from_side(_pid, 44) + _dx, _y = GODS_FLOOR + _dy;
        draw_sprite_ext(spr_xmas_tree, 0, _x, _y + 3, 1.45, 1.4, _fell * 0.5, make_colour_rgb(214, 220, 240), 1);
        if (_p.glow > 0 || winner == _pid)
        {
            gpu_set_blendmode(bm_add);
            draw_set_alpha((winner == _pid) ? 0.5 + 0.2 * sin(t * 0.2) : _p.glow / 60);
            draw_circle_colour(_x, _y - 70, 110, make_colour_rgb(255, 210, 110), c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        for (var _i = 0; _i < GODS_WIN; _i++)
        {
            var _at = slot_at(_pid, _i);
            if (_i < _p.shown) draw_gem(_at[0] + _dx, _at[1] + _dy, _p.gems[_i], (_i == GODS_WIN - 1) ? 1.1 : 0.72);
            else draw_sprite_ext(spr_xmas_diamond, 0, _at[0] + _dx, _at[1] + _dy, 0.55, 0.55, 0, make_colour_rgb(20, 40, 50), 0.6);
        }
        for (var _c = 0; _c < 3; _c++)
        {
            var _tx = from_side(_pid, _c * 32) - _pid * 32 + _dx, _edge = _c == 2;
            draw_sprite_part(spr_xmas_tiles, 0, _edge ? ((_pid == 0) ? 160 : 128) : 32, 0, 32, 32, _tx, _y);
            for (var _r = 1; _r < 4 - _c; _r++) draw_sprite_part(spr_xmas_tiles, 0, (_r == 3 - _c) ? 192 : (((_c + _r) mod 2 == 0) ? 64 : 96), 0, 32, 32, _tx, _y + _r * 32);
        }
    };

    static draw_plat = function(_pid, _l)
    {
        if (winner == 1 - _pid && end_t >= 40) return;
        var _x = from_side(_pid, _l.d), _in = min(1, _l.age / GODS_PLAT_POP), _a = _in, _dy = 0;
        if (winner < 0 && shaking(_l))
        {
            var _left = _l.life - _l.age;
            _x += sin(_l.age * 1.7) * 2;
            _dy = (1 - _left / GODS_PLAT_WARN) * 4;
            if (_left < 40 && (_left div 5) mod 2 == 0) _a = 0.55;
        }
        if (_in < 1)
        {
            gpu_set_blendmode(bm_add);
            draw_set_alpha(1 - _in);
            draw_ellipse_colour(_x - 80, _l.y - 26, _x + 80, _l.y + 50, make_colour_rgb(140, 210, 255), c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        draw_sprite_ext(spr_xmas_godledge, 0, _x, _l.y - 7 + _dy, 0.6 + 0.4 * _in, 0.6 + 0.4 * _in, 0, c_white, _a);
    };

    static draw_gem = function(_x, _y, _god, _scale = 1, _alpha = 1)
    {
        draw_sprite_ext(spr_xmas_diamond, 0, _x, _y, _scale, _scale, 0, xmas_god_colour(_god), _alpha);
        // (A twinkle now and then.)
        var _q = (t + _x * 3) mod 90;
        if (_q > 14 || _alpha < 1) return;
        var _r = dsin(_q / 14 * 180) * 8 * _scale;
        draw_line_width(_x - 5 * _scale - _r, _y - 6 * _scale, _x - 5 * _scale + _r, _y - 6 * _scale, 1.6);
        draw_line_width(_x - 5 * _scale, _y - 6 * _scale - _r, _x - 5 * _scale, _y - 6 * _scale + _r, 1.6);
    };

    static draw_thing = function(_g)
    {
        var _left = _g.life - _g.age, _a = (_g.state == "rest" && _left < GODS_GEM_FADE && (_left div 7) mod 2 == 0) ? 0.3 : 1;
        var _rest = _g.state == "rest", _bob = _rest ? abs(sin(t * 0.09)) * 3 : 0;
        gpu_set_blendmode(bm_add);
        draw_set_alpha((0.5 + 0.2 * sin(t * 0.12)) * _a);
        draw_circle_colour(_g.x, _g.y - _bob, 26, thing_colour(_g), c_black, false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        if (_g.kind == "gem") { draw_gem(_g.x, _g.y - _bob, _g.god, 1, _a); return; }
        var _s = min(1, _g.age / 14);
        draw_sprite_ext((_g.kind == "pepper") ? spr_xmas_pepper : spr_xmas_deercookie, 0, _g.x, _g.y + 11, _s, _s * (1 + 0.05 * sin(t * 0.15)), 0, c_white, _a);
    };

    /// Snake _p, as obj_player draws itself.
    static draw_snake = function(_p)
    {
        if (_p.gone) return;
        var _sn = obj_game.xmas.snakes[_p.who], _n = array_length(_p.segs);
        var _moving = abs(_p.vx) > 0.3 && _p.ground;
        var _al = (_p.safe_t > 0 && _p.blown_t == 0 && (_p.safe_t div 5) mod 2 == 0) ? 0.4 : 1;
        for (var _k = _n; _k >= 1; _k--)
        {
            var _q = _p.segs[_k - 1], _tail = _k == _n;
            var _s = 1 - _k / (_n + 2) * 0.45 + (_tail ? 0.2 : 0);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _q[0], _q[1] + (_moving ? sin(t * 0.35 + _k * 1.1) * 1.5 : 0), _s, _s, 0, c_white, _al);
        }
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_p.tongue_t > 0 || winner == _p.pid) _f = 2; else if (winner >= 0 || _p.out_t > 0 || _p.blown_t > 0) _f = 3;
        draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3 + (_moving ? sin(t * 0.4) : 0), _p.facing, 1, _p.out_t * 20 + _p.blown_t * 22 * _p.side, c_white, _al);
        // The reindeer cookie: antlers.
        if (_p.high_t > 0 && (_p.high_t > 100 || (_p.high_t div 6) mod 2 == 0)) for (var _l = 0; _l < 2; _l++)
        {
            draw_set_colour((_l == 0) ? make_colour_rgb(42, 26, 48) : make_colour_rgb(190, 122, 62));
            for (var _k = -1; _k <= 1; _k += 2)
            {
                var _x = _p.x - _p.facing * 3 + _k * 6, _y = _p.y - 17, _w = 5 - _l * 2.4;
                draw_line_width(_x, _y, _x + _k * 6, _y - 9, _w);
                draw_line_width(_x + _k * 6, _y - 9, _x + _k * 5, _y - 18, _w);
                draw_line_width(_x + _k * 4, _y - 6, _x + _k * 13, _y - 11, _w);
            }
        }
        draw_set_colour(c_white);
        if (_p.tongue_len > 0)
        {
            var _mx = mouth_x(_p), _my = _p.y + 6, _d = _p.facing, _tx = _mx + _d * _p.tongue_len, _k = tongue_size(_p);
            draw_set_colour(make_colour_rgb(140, 10, 40));
            draw_line_width(_mx, _my, _tx, _my, 5 * _k);
            draw_set_colour((_k > 1) ? make_colour_rgb(255, 84, 50) : make_colour_rgb(255, 90, 130));
            draw_line_width(_mx, _my - 1, _tx, _my - 1, 3 * _k);
            draw_line_width(_tx, _my, _tx + _d * WORD_FORK * _k, _my - 5 * _k, 3 * _k);
            draw_line_width(_tx, _my, _tx + _d * WORD_FORK * _k, _my + 5 * _k, 3 * _k);
            draw_set_colour(c_white);
        }
        // How long the pepper and the cookie still work.
        var _by = _p.y - 34 - ((_p.high_t > 0) ? 10 : 0);
        for (var _k = 0; _k < 2; _k++)
        {
            var _part = (_k == 0) ? _p.long_t / PEPPER_LONG : _p.high_t / GODS_LEAP;
            if (_part <= 0) continue;
            draw_set_colour(make_colour_rgb(20, 14, 60));
            draw_rectangle(_p.x - 17, _by, _p.x + 17, _by + 5, false);
            draw_set_colour(item_colour((_k == 0) ? "pepper" : "cookie"));
            draw_rectangle(_p.x - 16, _by + 1, _p.x - 16 + 32 * _part, _by + 4, false);
            draw_set_colour(c_white);
            _by -= 7;
        }
        if (_p.note_t == 0 && winner < 0) hud_text(_p.x, max(2, _by - 18), label(_p.pid), 0.42, fa_center, _sn.colour);
    };

    /// What snake _p says, over its head.
    static draw_note = function(_p)
    {
        if (_p.note_t <= 0) return;
        var _w = string_length(_p.note) * 8;
        // (On its own side of the column.)
        hud_text(from_side(_p.pid, clamp(from_side(_p.pid, _p.x), _w + 4, GODS_W / 2 - GODS_PILLAR - _w)), clamp(_p.y - 66 - ((_p.high_t > 0) ? 10 : 0), 50, GODS_H - 60), _p.note, 0.55, fa_center, _p.note_col, min(1, _p.note_t / 15));
    };

    /// Player _p's name, and its diamonds (640 x 360).
    static draw_score = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _left = _p.pid == 0;
        hud_text(_left ? 8 : 632, 4, _left ? label(0) + " " + _sn.name : _sn.name + " " + label(1), 0.42, _left ? fa_left : fa_right, _sn.colour);
        for (var _i = 0; _i < GODS_WIN; _i++)
        {
            var _x = _left ? 14 + _i * 14 : 626 - _i * 14, _have = _i < array_length(_p.gems);
            draw_sprite_ext(spr_xmas_diamond, 0, _x, 29, 0.46, 0.46, 0, _have ? xmas_god_colour(_p.gems[_i]) : make_colour_rgb(40, 48, 100), _have ? 1 : 0.8);
        }
    };

    static draw_over = function()
    {
        if (!draw_results(obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", "REMATCH")) return;
        for (var _i = 0; _i < 2; _i++) draw_result(_i, snakes[_i].who, winner == _i, true, string(array_length(snakes[_i].gems)) + " OUT OF " + string(GODS_WIN));
    };
}
