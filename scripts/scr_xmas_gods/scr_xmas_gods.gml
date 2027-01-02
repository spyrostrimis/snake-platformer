/// GODS REST YE MERRY: the temple heist of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on one PC,
/// online (see scr_xmas_gods_net), or for one against the computer (see scr_xmas_gods_cpu), on one screen, each on its
/// own side of a tall column.
///
/// Four gods' heads go round that column, and up and down it: Frost, Holly, Yule and Night. One looks at each snake,
/// one at us, and one is hidden behind. Each has a gem on its forehead. A tongue on the gem of a god that sleeps
/// (its eyes are shut) makes a small diamond jump out, onto one of that snake's platforms; if it's awake, even half,
/// a little magic shield stops the tongue. Now and then the column turns, always the same way, a quarter at a time.
/// Only a god that looks at a snake can sleep, and it's always awake when it comes there. One that was hit wakes up,
/// breathes its magic at the snake after a moment, often gets furious right after that (see below), and doesn't sleep
/// again before the column has turned: so there's one diamond at most each time a god comes round.
///
/// A diamond can't be taken in the air, only once it has landed, with the body or the tongue. It's gone after a while.
/// If its platform goes, it falls, and breaks on whatever it lands on, or is lost in the chasm. A snake that takes one
/// has it in the sack on its back, however many there are, and has to carry it home: in its corner they go
/// onto its Christmas tree, one after another. A snake that falls into the chasm loses all that's in its sack. The
/// first with GODS_WIN of them on its tree wins, and the other one's ledge breaks off.
///
/// At first there is a floor, and the two gods that look at the snakes sleep. During 3, 2, 1 it falls into the chasm,
/// which wakes them, and a second later the game starts. Only the ledge
/// in each corner stays, with the tree: there a snake that fell comes back. The platforms come and go, each side has its
/// own, and nobody knows where the next one comes, how wide it is or how long it stays (see grow). Some are gold and
/// glide about, some are cracked ice and break under a snake. What's sure is only that each can be reached with a
/// jump from another one, and that soon there is a way from the ledge to the column.
///
/// A god that is awake breathes its magic at its snake now and then (its gem glows first), and soon if its shield was
/// poked. That does no harm, but blows the snake away from the column, often into the chasm. A parry (the tail in
/// a half circle before the snake, as in the levels: what comes from behind still hits) sends it to the other snake; if that
/// one parries it too, it's gone.
///
/// One robbed god in GODS_REVENGE gets furious, and any other one now and then by chance (one in GODS_RAGE, each time it
/// comes to a snake). Then its snake gets its worst (see unleash): Frost lets icicles fall and the platforms freeze, Holly
/// sends thorny vines up out of the chasm, Yule sends beams of fire out of the sky onto two platforms, and Night
/// puts out the light and throws stars. A snake hit by any of these dies, parry or not, and loses all that's in its sack.
/// After that it stays awake until the column turns, so it does this once at most each time.
///
/// Both snakes get the same thing at the same time: the pepper-mushroom (a long tongue, as in LETTER HISS-TERIA; the
/// ordinary one is shorter than there) or
/// the reindeer cookie (jumps that go on for as long as Jump is held, as in BEST SERVED COLD).
///
/// The whole game is one struct, obj_game.xmas.heist (HissGods), played while obj_game's state is "xgods". Like the
/// others, nothing of it is in a room. Things are placed in units of 1200 x 675, the whole screen (as big as the
/// chocolate level of LETTER HISS-TERIA). Where something is on
/// one side is often its d: how far it is from that side's edge of the screen (see from_side).
#macro GODS_W 1200
#macro GODS_H 675
#macro GODS_WIN 5               // diamonds on the tree that win
#macro GODS_UNPACK 11          // steps from one diamond out of the sack to the next
#macro GODS_FLOOR 575           // the ledges' y, and the floor's at the start
#macro GODS_HOME 96             // how wide a snake's own ledge is
#macro GODS_NEAR 488            // the nearest a snake gets to the column (d)
#macro GODS_PILLAR 36           // half as wide as the column
#macro GODS_QUAKE 50            // steps of the 180 before GO until the floor begins to fall...
#macro GODS_FALLEN 120          // ... and until all of it has: the game starts a second later
#macro GODS_LOW 490             // the heads go from here...
#macro GODS_HIGH 200            // ... to here...
#macro GODS_ROUND 720           // ... and back, in so many steps...
#macro GODS_HASTE 0.03          // ... and that much faster with every diamond won
#macro GODS_OUT 56              // the heads are this far from the column's middle...
#macro GODS_GEM_X 34            // ... and their gems this far from the head's middle, sideways...
#macro GODS_GEM_Y 26            // ... and up
#macro GODS_TURN 40             // steps a quarter turn takes
#macro GODS_TURN_EVERY 540      // steps from one turn to the next (more if a god that was robbed isn't done yet)
#macro GODS_GRIND 45            // how many of these it shakes first
#macro GODS_AWAKE 80            // steps a god stays awake (and up to GODS_AWAKE_MORE more)...
#macro GODS_AWAKE_MORE 180
#macro GODS_YAWN 55             // ... its eyes are half shut...
#macro GODS_SLEEP 170           // ... it sleeps (and up to GODS_SLEEP_MORE more)...
#macro GODS_SLEEP_MORE 110
#macro GODS_STIR 45             // ... how many of these it stirs before it wakes
#macro GODS_STUNG 60            // steps from a hit until the robbed god breathes its magic (its gem glows meanwhile)...
#macro GODS_GRUDGE 210          // ... and until it lets loose (it's furious GODS_WRATH steps before)...
#macro GODS_REVENGE 2           // ... if it does: one robbed god in so many
#macro GODS_RAGE 6              // one god in so many gets furious by itself, each time it comes to a snake
#macro GODS_CAST 230            // steps from one breath of magic to the next on a side (and up to as many more)
#macro GODS_CAST_WARN 48        // ... of which the gem glows before it
#macro GODS_CAST_SPEED 4.2
#macro GODS_BACK_SPEED 6.4     // ... and after a parry
#macro GODS_TONGUE 75           // how far a tongue reaches (with the pepper: PEPPER_REACH)
#macro GODS_TONGUE_EVERY 31     // steps from one shot of it to the next (it's back after 19)
#macro GODS_PARRY_R 42          // how near something gets to a parrying snake
#macro GODS_PARRY_ARC 90        // the shield: so many degrees up and down from where the snake looks (a half circle)...
#macro GODS_PARRY_SLACK 10      // ... and a little more counts, as the tail's pieces are round
#macro GODS_BLOWN 32            // steps a snake is blown about by it
#macro GODS_SAFE 90             // steps nothing can blow it away again (nor kill it, when it has just come back)
#macro GODS_BACK 56             // steps a snake that fell takes to get back
#macro GODS_PLATS 5             // so many platforms on a side
#macro GODS_PLAT_POP 18         // steps one takes to come
#macro GODS_PLAT_LIFE 330       // steps it stays (and up to GODS_PLAT_MORE more)...
#macro GODS_PLAT_MORE 520
#macro GODS_PLAT_WARN 85        // ... how many of these it shakes before it falls
#macro GODS_PLAT_HOLD 300       // the most steps one stays longer because there's no other way to the column yet
#macro GODS_CRUMBLE 42          // steps cracked ice holds a snake
#macro GODS_PERCH 423           // a platform that comes as near to the column as this (d) is good for its gems
#macro GODS_WRATH 80            // steps a furious god gathers its powers
#macro GODS_SMOKE 45            // Yule: steps a platform smokes, with a thin ray on it...
#macro GODS_BEAM 28             // ... a beam of fire stands on it...
#macro GODS_BURN 255            // ... and it burns, from when the beam strikes
#macro GODS_ICE 480             // Frost: steps the platforms are slippery
#macro GODS_VINE_WARN 55        // Holly: steps the leaves rustle down in the chasm...
#macro GODS_VINE_STAY 210       // ... and the vines are there
#macro GODS_DARK 480            // Night: steps it's dark
#macro GODS_GEM_FLY 52          // steps a diamond is in the air
#macro GODS_GEM_LIFE 420        // steps it lies there
#macro GODS_GEM_FADE 130        // how many of its last steps it blinks
#macro GODS_ITEM_FIRST 420      // steps until the first mushroom or cookie
#macro GODS_ITEM_EVERY 840      // ... and from one to the next
#macro GODS_ITEM_LIFE 540       // steps it stays
#macro GODS_LEAP 660            // steps the reindeer cookie works (the pepper: PEPPER_LONG)

/// Starts a heist (obj_game), from its card (_learn: first it shows how it's played) or for a rematch.
function xmas_gods_start(_learn = false)
{
    with (obj_game)
    {
        xmas_gods_free();
        xmas.heist = new HissGods(character);
        if (xmas_cpu_on()) xmas_gods_cpu_join(xmas.heist, xmas.cpu);
        if (_learn) xmas.heist.howto = xmas_gods_howto(character, 0);
        state = "xgods";
        xmas_games_music();
    }
}

function xmas_gods_free()
{
    xmas_howto_end(obj_game.xmas.heist);
    obj_game.xmas.heist = undefined;
}

/// One step of the state "xgods" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_gods_step(_menu, _pause)
{
    if (!is_undefined(xmas_event_online())) xmas_gods_net_step(_menu, _pause);
    else xmas_event_step(obj_game.xmas.heist, _menu, _pause, xmas_gods_start, xmas_gods_free);
}

/// Draws the heist over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_gods_draw() { if (!xmas_howto_draw(obj_game.xmas.heist)) obj_game.xmas.heist.draw(); }

/// The colour of the gem and the diamonds of god _god (0 Frost, 1 Holly, 2 Yule, 3 Night).
function xmas_god_colour(_god)
{
    static _cols = [make_colour_rgb(90, 208, 255), make_colour_rgb(92, 232, 112), make_colour_rgb(255, 104, 78), make_colour_rgb(255, 218, 84)];
    return _cols[_god];
}

/// The head of god _god, its middle at (_x, _y), turned by _ang degrees: 0 it looks at us, 90 to the right, -90 to
/// the left, 180 away. _eyes: 0 shut, 1 half shut, 2 open.
/// _eyes 3: furious.
/// (What looks sideways is drawn turned only two thirds of the way: more of its face is seen, and its gem.)
function xmas_draw_god(_god, _eyes, _x, _y, _ang, _scale = 1, _col = c_white, _breath = 1)
{
    var _turn = abs(angle_difference(_ang, 0)), _way = (angle_difference(_ang, 0) < 0) ? -1 : 1;
    var _cell = clamp(round(_turn * 2 / 3 / 15), 0, 8);
    var _row = (_eyes == 3) ? _god : _god * 3 + _eyes;
    draw_sprite_part_ext((_eyes == 3) ? spr_xmas_godfury : spr_xmas_gods, 0, _cell * 128, _row * 140, 128, 140, _x - _way * 64 * _scale, _y + 50 * _scale - 132 * _scale * _breath, _way * _scale, _scale * _breath, _col, 1);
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
    gods = [];                  // { state (awake, yawn, sleep, hit), t (steps left of it), shield (steps left), cast (steps since its gem began to glow),
                                //   up (it won't sleep again before the column turns), fury (steps until it's furious; -1: it won't be), raged (it was, this time) }
    for (var _i = 0; _i < 4; _i++) array_push(gods, { state: (_i mod 2 == 1) ? "sleep" : "awake", t: 100000, shield: 0, cast: 0, up: false, fury: -1, raged: false });
    cast_wait = [GODS_CAST, GODS_CAST];
    magic = [];                 // what they breathe: { kind (breath, icicle, star), god, pid (whom it's for), x, y, vx, vy, age, wait, back (parried) }
    wrath = [undefined, undefined];     // the god on each side that's gathering its powers: { god, t }
    rain = [undefined, undefined];      // Frost's icicles or Night's stars still to come on each side: { god, left, t }
    vines = [];                 // Holly's: { pid, x, high (y of its top), t }
    ice_t = [0, 0];             // steps left of the slippery platforms on each side...
    dark_t = [0, 0];            // ... and of the dark
    plats = [];                 // { pid (whose side), kind (plain, glide, lift, crack), d (its middle), y, half (half as wide as it is),
                                //   home_d, home_y, sway (how far it goes from there), pace, age, life, fire (steps left),
                                //   held (steps it stays longer, see needed) }
    plat_t = [0, 0];            // steps until the next one on each side
    rubble = [];                // what falls into the chasm: { x, y, vx, vy, ang, turn, tile (of the floor; -1: a platform), half, look }
    things = [];                // diamonds, mushrooms and cookies: { kind, pid (whose side), god, x, y, state (fly, rest, fall, tongue), age,
                                //   on (its platform), off (how far from its middle), ... }
    flying = [];                // diamonds on their way to a tree: { pid, god, x, y, slot, age }
    item_t = GODS_ITEM_FIRST;
    item_next = choose("pepper", "cookie");
    ledge = { kind: "ledge", y: GODS_FLOOR, home_y: GODS_FLOOR, d: GODS_HOME / 2, home_d: GODS_HOME / 2, half: GODS_HOME / 2, age: 100, life: infinity, fire: 0 };      // (the snakes' own ledges, and the floor)
    floor_cols = 15;            // the floor is so many pieces of 32 on each side
    snakes = [];
    for (var _i = 0; _i < 2; _i++)
    {
        var _s = (_i == 0) ? 1 : -1;
        var _p =
        {
            pid: _i, who: (_i == 0) ? _first : xmas_second_snake(_first),
            side: _s,                               // the way to the column: 1 right, -1 left
            x: from_side(_i, 58), y: GODS_FLOOR - 12, vx: 0, vy: 0,
            facing: _s, ground: true, coyote: 0, buffer: 0, blink: 0,
            lift: false,                            // going up, with Jump still held (after a cookie)
            tongue_t: 0, tongue_len: 0, tongue_max: GODS_TONGUE,
            tongue_cd: 0,                           // steps until it can shoot out again
            poked: false,                           // this tongue has met a gem already
            long_t: 0, high_t: 0,                   // steps left of the pepper and of the cookie
            blown_t: 0, safe_t: 0,
            fresh_t: 0,                             // steps left in which nothing can kill it, once it's back
            parry_t: 0, parry_cd: 0, parry_air: false, parry_safe: 0, parry_flash: 0, parried: false,   // (as in BEST SERVED COLD)
            on: undefined,                          // the platform it stands on
            out_t: 0, out_x: 0, out_y: 0,           // steps until it's back on its ledge, and where it fell
            gone: false,                            // (the loser, at the end)
            sack: [], unpack: 0,                    // whose diamonds it has in its sack, and steps until the next one goes to the tree
            gems: [], shown: 0,                     // whose diamonds it has brought home, and how many of them hang there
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

    /// Snake _who has won.
    static award = function(_who) { xmas_games_won(_who); };
    static tally = function() { return undefined; };     // the score on the results, if it isn't Peto's and Sockee's cups

    /// The sounds that only the Hiss-mas Games have. (The pages that show how it's played have their own.)
    static chime = function(_name) { xmas_sfx(_name); };

    static tell = function(_p, _text, _col = c_white, _time = 60) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    // ---------- Playing ----------

    static step = function()
    {
        t++;
        if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            step_floor();
            if (t > GODS_FALLEN) step_plats();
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
            step_gods();
            step_plats();
            step_wrath();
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

    /// When piece _c of the floor falls (t, before GO): the ones at the column first.
    static floor_falls = function(_c) { return round(lerp(GODS_FALLEN, GODS_QUAKE, _c / (floor_cols - 1))); };

    static step_floor = function()
    {
        if (t == 14) { sound("growl"); shake = GODS_FALLEN - 20; }
        if (t < GODS_QUAKE && t mod 5 == 0) puff(random_range(GODS_HOME, GODS_W - GODS_HOME), GODS_FLOOR, 4, c_white, 2);
        for (var _c = 0; _c < floor_cols; _c++)
        {
            if (t != floor_falls(_c)) continue;
            for (var _i = 0; _i < 2; _i++)
            {
                var _x = from_side(_i, GODS_HOME + _c * 32 + 16);
                array_push(rubble, { x: _x, y: GODS_FLOOR, vx: random_range(-0.6, 0.6), vy: 0, ang: 0, turn: random_range(-2, 2), tile: _c mod 2, half: 16, look: 0 });
                puff(_x, GODS_FLOOR, 4, c_white, 2.4);
            }
            if (_c mod 3 == 1) sound("smash");
        }
        if (t == GODS_QUAKE)
        {
            chime("boom");
            rouse();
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

    /// How far the heads go in a step (see ride).
    static ride_pace = function() { return 360 / GODS_ROUND * (1 + GODS_HASTE * (array_length(snakes[0].gems) + array_length(snakes[1].gems))); };

    static step_gods = function()
    {
        ride += ride_pace();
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
            if (busy(0) || busy(1)) turn_wait = max(turn_wait, GODS_GRIND + 1);
            if (turn_wait == GODS_GRIND) sound("rattle");
            if (turn_wait <= 0) turn(turn_dir);
        }

        for (var _i = 0; _i < 4; _i++) if (gods[_i].shield > 0) gods[_i].shield--;
        if (turn_t > 0) return;

        for (var _i = 0; _i < 2; _i++)
        {
            var _k = god_of(_i), _g = gods[_k];
            doze(_g);

            // Furious. (It waits for a snake that isn't there.)
            if (_g.fury > 0) _g.fury--;
            if (_g.fury == 0 && !_g.raged)
            {
                _g.up = true;
                if (_g.state != "hit") _g.state = "awake";
                if (snakes[_i].out_t == 0)
                {
                    _g.raged = true;
                    _g.cast = 0;
                    wrath[_i] = { god: _k, t: 0 };
                    shake = max(shake, 24);
                    sound("growl");
                    sound("charge");
                }
            }
            if (!is_undefined(wrath[_i])) continue;

            // A breath of magic.
            if (_g.cast > 0)
            {
                _g.cast = next_cast(_g);
                if (_g.cast <= GODS_CAST_WARN) continue;
                _g.cast = 0;
                cast_wait[_i] = GODS_CAST + irandom(GODS_CAST);
                breathe(_i);
            }
            else if (_g.state == "awake" && --cast_wait[_i] <= 0 && snakes[_i].out_t == 0) { _g.cast = 1; sound("charge"); }
        }
    };

    /// How far god _g's magic is in the next step: over GODS_CAST_WARN, it breathes it. A god that was robbed takes GODS_STUNG steps.
    static next_cast = function(_g) { return (_g.state == "hit") ? max(1, GODS_CAST_WARN + 1 - ceil(GODS_CAST_WARN * _g.t / GODS_STUNG)) : _g.cast + 1; };

    /// God _g, that looks at a snake, falls asleep and wakes up.
    static doze = function(_g)
    {
        _g.t--;
        if (_g.state == "sleep" && _g.t == GODS_STIR) sound("chat");
        if (_g.t > 0 || _g.cast > 0) return;
        switch (_g.state)
        {
            case "awake":
                if (_g.up) break;
                _g.state = "yawn";
                _g.t = GODS_YAWN;
                break;
            case "yawn": _g.state = "sleep"; _g.t = GODS_SLEEP + irandom(GODS_SLEEP_MORE); break;
            case "hit": _g.state = "awake"; break;
            default: _g.state = "awake"; _g.t = GODS_AWAKE + irandom(GODS_AWAKE_MORE); break;
        }
    };

    /// True while the god on player _pid's side isn't done with the snake there: the column waits for it.
    static busy = function(_pid)
    {
        var _g = gods[god_of(_pid)];
        return _g.state == "hit" || (_g.up && _g.fury >= 0 && !_g.raged) || !is_undefined(wrath[_pid]);
    };

    /// All the gods are awake, and nothing that happened to them counts any more. It's chance if one gets furious.
    static rouse = function()
    {
        for (var _i = 0; _i < 4; _i++)
        {
            var _g = gods[_i];
            _g.state = "awake";
            _g.t = GODS_AWAKE + irandom(GODS_AWAKE_MORE);
            _g.cast = 0;
            _g.up = false;
            _g.raged = false;
            _g.fury = (irandom(GODS_RAGE - 1) == 0) ? irandom_range(60, GODS_TURN_EVERY - GODS_GRIND - 20) : -1;
        }
    };

    /// The column turns by a quarter: _dir 1, the god in front goes to the right.
    static turn = function(_dir)
    {
        turn_dir = _dir;
        turn_t = 1;
        turn_wait = GODS_TURN_EVERY;
        rouse();
        for (var _i = 0; _i < 2; _i++) cast_wait[_i] = max(cast_wait[_i], 70);
        sound("rebound");
        sound("charge");
    };

    /// Snake _p's tongue and the gem of the god before it.
    static poke = function(_p)
    {
        if (_p.tongue_t == 0 || _p.poked || turn_t > 0) return;
        // (A shield if it's awake; if not, its diamond jumps out.)
        var _gx = gem_x(_p.pid), _gy = gem_y(), _k = god_of(_p.pid), _g = gods[_k];
        if (!on_tongue(_p, _gx, _gy, 11)) return;
        _p.poked = true;
        if (!asleep(_g))
        {
            _p.tongue_t = max(_p.tongue_t, 12);
            bounced(_p, _k);
            return;
        }
        robbed(_p, _k);
        drop_gem(_p.pid, _k, _gx, _gy);
    };

    /// Snake _p's tongue met the shield of god _k, which soon breathes its magic.
    static bounced = function(_p, _k)
    {
        cast_wait[_p.pid] = min(cast_wait[_p.pid], 20);
        show_bounced(_p, _k);
    };

    static show_bounced = function(_p, _k)
    {
        gods[_k].shield = 28;
        puff(gem_x(_p.pid) - _p.side * 10, gem_y(), 10, xmas_god_colour(_k), 2.6);
        sound("guard");
        sound("clank");
        tell(_p, (gods[_k].state == "yawn") ? "NOT YET!" : "IT'S AWAKE!", make_colour_rgb(255, 170, 120), 50);
    };

    /// Snake _p hit the gem of god _k! That wakes it up, and it won't forgive.
    static robbed = function(_p, _k)
    {
        show_robbed(_p, _k);
        // (Online the column may have turned before the host hears of it.)
        if (turn_t > 0 || god_of(_p.pid) != _k) return;
        var _g = gods[_k];
        _g.state = "hit";
        _g.t = GODS_STUNG;
        _g.cast = 1;
        sound("charge");
        _g.up = true;
        // (Its chance to get furious by itself is gone: this one counts.)
        if (!_g.raged) _g.fury = (irandom(GODS_REVENGE - 1) == 0) ? GODS_GRUDGE - GODS_WRATH : -1;
    };

    static show_robbed = function(_p, _k)
    {
        shake = 12;
        puff(gem_x(_p.pid), gem_y(), 26, xmas_god_colour(_k), 4);
        chime("glass");
        sound("boss_hit");
        tell(_p, "BULLSEYE!", make_colour_rgb(160, 255, 140), 50);
    };

    /// The god on player _pid's side, _god, breathes its magic at the snake there.
    static breathe = function(_pid, _god = god_of(_pid))
    {
        var _p = snakes[_pid], _x = from_side(_pid, GODS_W / 2 - GODS_OUT - 44), _y = head_y + 22;
        var _a = point_direction(_x, _y, _p.x, _p.y - 2);
        add_magic({ kind: "breath", god: _god, pid: _pid, x: _x, y: _y, vx: lengthdir_x(GODS_CAST_SPEED, _a), vy: lengthdir_y(GODS_CAST_SPEED, _a), age: 0, wait: 0, back: false });
        sound("throw_");
        sound("hiss");
    };

    static add_magic = function(_m) { array_push(magic, _m); };

    static step_magic = function()
    {
        for (var _i = array_length(magic) - 1; _i >= 0; _i--)
        {
            var _m = magic[_i], _p = snakes[_m.pid];
            _m.age++;
            // (An icicle hangs there for a moment.)
            if (_m.wait > 0) { if (--_m.wait == 0) sound("snap"); continue; }
            if (_m.back && _m.age < 200)
            {
                // Sent back, it turns towards the snake.
                var _a = point_direction(0, 0, _m.vx, _m.vy);
                _a += clamp(angle_difference(point_direction(_m.x, _m.y, _p.x, _p.y - 3), _a), -2, 2);
                _m.vx = lengthdir_x(GODS_BACK_SPEED, _a);
                _m.vy = lengthdir_y(GODS_BACK_SPEED, _a);
            }
            _m.x += _m.vx;
            _m.y += _m.vy;
            if (_m.age mod (_m.back ? 2 : 3) == 0) puff(_m.x, _m.y, 1, xmas_god_colour(_m.god), 0.8);
            if ((_p.out_t == 0 && meets(_p, _m)) || _m.x < -60 || _m.x > GODS_W + 60 || _m.y < -90 || _m.y > GODS_H + 40) array_delete(magic, _i, 1);
        }
    };

    /// True if magic _m is used up on snake _p.
    static meets = function(_p, _m)
    {
        var _d = point_distance(_m.x, _m.y, _p.x, _p.y - 3);
        // (Icicles and stars are a furious god's: no parry helps.)
        if (_m.kind != "breath")
        {
            if (_d >= 23 || _p.fresh_t > 0) return false;
            falls(_p, _m.god);
            return true;
        }
        if (_d < GODS_PARRY_R && covers(_p, _m.x, _m.y)) return parried(_p, _m);
        if (_d >= 23 || _p.safe_t > 0 || _p.parry_safe > 0) return false;
        blow(_p, _m.god, _m.x, _m.y);
        return true;
    };

    /// Snake _p parries magic _m: it goes to the other snake. True if it came from there already: then it's gone.
    static parried = function(_p, _m)
    {
        parry_block(_p, _m.x, _m.y);
        if (_m.back) { puff(_m.x, _m.y, 16, xmas_god_colour(_m.god), 3); tell(_p, "NO, THANK YOU!", make_colour_rgb(190, 230, 255), 50); return true; }
        var _to = snakes[1 - _p.pid], _a = point_direction(_m.x, _m.y, _to.x, _to.y - 3);
        _m.pid = _to.pid;
        _m.back = true;
        _m.age = 0;
        _m.vx = lengthdir_x(GODS_BACK_SPEED, _a);
        _m.vy = lengthdir_y(GODS_BACK_SPEED, _a);
        sound("throw_");
        tell(_p, "SPECIAL DELIVERY!", make_colour_rgb(190, 230, 255), 55);
        return false;
    };

    /// Something that came from (_x, _y) breaks on snake _p's shield.
    static parry_block = function(_p, _x, _y)
    {
        if (_p.parry_flash == 0) sound("parry");
        _p.parried = true;
        _p.parry_flash = 8;
        puff(_x, _y, 8, make_colour_rgb(200, 240, 255), 2.6);
    };

    /// Magic of god _god, at (_x, _y), blows snake _p away from the column.
    static blow = function(_p, _god, _x, _y)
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
        _p.parry_t = 0;
        let_go(_p);
        puff(_x, _y, 22, xmas_god_colour(_god), 3.4);
        sound("hurt");
        tell(_p, _words[_god], xmas_god_colour(_god), 55);
    };

    // ---------- What a furious god does ----------

    static step_wrath = function()
    {
        for (var _i = 0; _i < 2; _i++)
        {
            if (ice_t[_i] > 0) ice_t[_i]--;
            if (dark_t[_i] > 0) dark_t[_i]--;
            var _w = wrath[_i];
            if (is_undefined(_w)) continue;
            _w.t++;
            if (_w.t < GODS_WRATH && _w.t mod 12 == 0) shake = max(shake, 14);
            if (_w.t == GODS_WRATH) unleash(_w.god, _i);
            if (_w.t > GODS_WRATH + 50) wrath[_i] = undefined;
        }
        for (var _i = 0; _i < 2; _i++) if (!is_undefined(rain[_i])) step_rain(_i);
        step_vines();
    };

    /// The powers of god _god, on player _pid's side.
    static unleash = function(_god, _pid)
    {
        var _p = snakes[_pid];
        shake = 34;
        chime("boom");
        switch (_god)
        {
            case 0:
                ice_t[_pid] = GODS_ICE;
                rain[_pid] = { god: 0, left: 8, t: 20 };
                break;

            case 1:
                // One where the snake is, and the others not too near it.
                var _ds = [clamp(from_side(_pid, _p.x), GODS_HOME + 30, GODS_NEAR - 10)];
                for (var _k = 0; _k < 30 && array_length(_ds) < 3; _k++)
                {
                    var _d = random_range(GODS_HOME + 30, GODS_NEAR - 10), _free = true;
                    for (var _i = 0; _i < array_length(_ds); _i++) if (abs(_ds[_i] - _d) < 100) _free = false;
                    if (_free) array_push(_ds, _d);
                }
                for (var _i = 0; _i < array_length(_ds); _i++) array_push(vines, { pid: _pid, x: from_side(_pid, _ds[_i]), high: random_range(190, 330), t: -_i * 14 });
                sound("rattle");
                break;

            case 2:
                // The platform the snake is on, and another one.
                var _all = [];
                for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid == _pid && holds(plats[_i])) array_push(_all, plats[_i]);
                _all = array_shuffle(_all);
                if (_p.ground && !is_undefined(_p.on) && _p.on.kind != "ledge") array_insert(_all, 0, _p.on);
                for (var _i = 0, _n = 0; _i < array_length(_all) && _n < 2; _i++)
                {
                    var _l = _all[_i];
                    if (_l.fire > 0) continue;
                    // (One beam after the other.)
                    _l.fire = GODS_SMOKE + GODS_BURN + _n * 14;
                    // (It doesn't fall before the fire is out.)
                    _l.life = max(_l.life, _l.age + _l.fire + GODS_PLAT_WARN + 1);
                    _n++;
                }
                break;

            case 3:
                dark_t[_pid] = GODS_DARK;
                rain[_pid] = { god: 3, left: 7, t: 50 };
                break;
        }
    };

    static step_rain = function(_pid)
    {
        var _p = snakes[_pid], _r = rain[_pid], _god = _r.god;
        if (--_r.t > 0) return;
        if (_p.out_t > 0) { _r.t = 10; return; }
        _r.t = 46 + irandom(14);
        if (_god == 0)
        {
            var _d = clamp(from_side(_pid, _p.x + _p.vx * 24) + random_range(-60, 60), 20, GODS_NEAR);
            add_magic({ kind: "icicle", god: 0, pid: _pid, x: from_side(_pid, _d), y: 30, vx: 0, vy: 7.6, age: 0, wait: 38, back: false });
            sound("chat");
        }
        else
        {
            var _x = _p.x + choose(-1, 1) * random_range(80, 300), _a = point_direction(_x, -20, _p.x, _p.y);
            add_magic({ kind: "star", god: 3, pid: _pid, x: _x, y: -20, vx: lengthdir_x(5.6, _a), vy: lengthdir_y(5.6, _a), age: 0, wait: 0, back: false });
            sound("whip");
        }
        if (--_r.left <= 0) rain[_pid] = undefined;
    };

    /// The y of the top of vine _v.
    static vine_top = function(_v)
    {
        var _q = min(1, (_v.t - GODS_VINE_WARN) / 16, (GODS_VINE_WARN + GODS_VINE_STAY - _v.t) / 24);
        return lerp(GODS_H + 30, _v.high, max(0, _q));
    };

    static step_vines = function()
    {
        for (var _i = array_length(vines) - 1; _i >= 0; _i--)
        {
            var _v = vines[_i], _p = snakes[_v.pid];
            _v.t++;
            if (_v.t < GODS_VINE_WARN) { if (_v.t mod 4 == 0) puff(_v.x + random_range(-20, 20), GODS_H - 12, 1, xmas_god_colour(1), 3); continue; }
            if (_v.t == GODS_VINE_WARN) { sound("whip"); puff(_v.x, GODS_H - 10, 14, xmas_god_colour(1), 4); }
            if (_p.out_t == 0 && _p.fresh_t == 0 && abs(_p.x - _v.x) < 24 && _p.y + 8 > vine_top(_v)) falls(_p, 1);
            if (_v.t >= GODS_VINE_WARN + GODS_VINE_STAY) array_delete(vines, _i, 1);
        }
    };

    static burning = function(_l) { return _l.fire > 0 && _l.fire <= GODS_BURN; };

    /// How wide the beam of fire on platform _l is to each side; 0 if there's none (any more).
    static beam_half = function(_l)
    {
        var _t = GODS_BURN - _l.fire;
        return (_l.fire > 0 && _t >= 0 && _t < GODS_BEAM) ? min(_l.half, 44) * min(1, (GODS_BEAM - _t) / 14) : 0;
    };

    /// The beam on platform _l kills a snake above it, too.
    static scorch = function(_l, _x)
    {
        var _p = snakes[_l.pid], _w = beam_half(_l);
        if (_w == 0 || _p.out_t > 0 || _p.fresh_t > 0 || winner >= 0 || abs(_p.x - _x) > _w + 6 || _p.y > _l.y) return;
        falls(_p, 2);
    };

    // ---------- The platforms ----------

    static holds = function(_l) { return _l.age >= GODS_PLAT_POP && _l.age < _l.life; };
    static shaking = function(_l) { return _l.age > _l.life - GODS_PLAT_WARN; };

    /// True if a snake can jump from platform _a to _b. (With a little to spare.)
    static hops = function(_a, _b)
    {
        var _rise = _a.home_y - _b.home_y;
        if (_rise > 118) return false;
        var _time = (11.4 + sqrt(130 - 0.9 * _rise)) / 0.45;
        return abs(_a.home_d - _b.home_d) - _a.half - _b.half <= 3.3 * _time * 0.62;
    };

    /// The platforms on player _pid's side that can be reached from the ledge, and the ledge itself. Not counting _but,
    /// those that are about to fall, and (if not _held) those that only stay until there's another way.
    static linked = function(_pid, _but = undefined, _held = true)
    {
        var _got = [ledge], _left = [];
        for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid == _pid && plats[_i] != _but && !shaking(plats[_i]) && (_held || plats[_i].held == 0)) array_push(_left, plats[_i]);
        for (var _i = 0; _i < array_length(_got); _i++) for (var _j = array_length(_left) - 1; _j >= 0; _j--)
        {
            if (!hops(_got[_i], _left[_j])) continue;
            array_push(_got, _left[_j]);
            array_delete(_left, _j, 1);
        }
        return _got;
    };

    /// True if one of _all is near enough to the column for its gems.
    static perch = function(_all)
    {
        for (var _i = 0; _i < array_length(_all); _i++) if (_all[_i].home_d + _all[_i].half > GODS_PERCH) return true;
        return false;
    };

    /// True if there's a way to the column, but not without platform _l, which should fall soon. (It isn't kept for ever.)
    static needed = function(_l) { return _l.held < GODS_PLAT_HOLD && perch(linked(_l.pid)) && !perch(linked(_l.pid, _l)); };

    static step_plats = function()
    {
        for (var _i = array_length(plats) - 1; _i >= 0; _i--)
        {
            var _l = plats[_i], _x = from_side(_l.pid, _l.d);
            _l.age++;
            if (_l.age == GODS_PLAT_POP) sound("ball");
            // (One that is needed for the way to the column stays until there's another: grow makes one.)
            if (_l.age == _l.life - GODS_PLAT_WARN && needed(_l)) { _l.life += 20; _l.held += 20; plat_t[_l.pid] = min(plat_t[_l.pid], 10); }
            if (shaking(_l) && _l.age mod 9 == 0) puff(_x + random_range(-_l.half, _l.half), _l.y + 6, 1, c_white, 1);
            if (_l.fire > 0)
            {
                _l.fire--;
                if (_l.fire > GODS_BURN && _l.fire mod 4 == 0) puff(_x + random_range(-_l.half, _l.half), _l.y, 1, make_colour_rgb(120, 100, 110), 1.6);
                if (_l.fire == GODS_BURN) { shake = max(shake, 16); chime("boom"); sound("hiss"); puff(_x, _l.y, 26, make_colour_rgb(255, 170, 60), 4.4); }
                scorch(_l, _x);
                if (burning(_l) && _l.fire mod 7 == 0) puff(_x + random_range(-_l.half, _l.half), _l.y - 14, 1, make_colour_rgb(255, 170, 60), 1.6);
            }
            if (_l.age >= _l.life)
            {
                array_delete(plats, _i, 1);
                sound("rattle");
                plat_falls(_l);
            }
            else if (_l.sway > 0 && _l.age > GODS_PLAT_POP) glide(_l);
        }
        for (var _i = 0; _i < 2; _i++) grow(_i);
    };

    /// Platform _l goes to and fro, or up and down, with the snake on it.
    static glide = function(_l)
    {
        var _o = _l.sway * sin((_l.age - GODS_PLAT_POP) * _l.pace), _side = _l.kind == "glide", _p = snakes[_l.pid];
        var _dd = (_side ? _l.home_d + _o : _l.home_d) - _l.d, _dy = (_side ? _l.home_y : _l.home_y + _o) - _l.y;
        _l.d += _dd;
        _l.y += _dy;
        if (_p.ground && _p.on == _l && _p.out_t == 0) { _p.x += _p.side * _dd; _p.y += _dy; }
    };

    /// A new platform on player _pid's side, when it's time: anywhere, and of any size, as long as there's room and a snake can
    /// jump to it from another one. If there's no way to the column, or only one that should be gone, the next ones make one.
    static grow = function(_pid)
    {
        if (--plat_t[_pid] > 0) return;
        var _links = linked(_pid, undefined, false), _need = !perch(_links), _n = 0;
        for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid == _pid && !shaking(plats[_i]) && plats[_i].held == 0) _n++;
        if (_n >= GODS_PLATS + (_need ? 2 : 0)) return;
        var _best = undefined, _most = -infinity;
        repeat (50)
        {
            var _half = 16 * choose(2, 2, 2, 3, 3, 3, 4, 4, 5), _kind = choose("plain", "plain", "plain", "plain", "plain", "plain", "glide", "glide", "lift", _need ? "plain" : "crack", _need ? "plain" : "crack");
            var _sway = (_kind == "glide") ? random_range(28, 66) : ((_kind == "lift") ? random_range(22, 40) : 0);
            var _y = random_range(212, 540), _in = _half + ((_kind == "glide") ? _sway : 0);
            // (Over the tree there's room too.)
            var _l = { pid: _pid, kind: _kind, d: random_range((_y < 400) ? _in + 14 : GODS_HOME + _in + 12, GODS_NEAR + 14 - _in), y: _y, half: _half, sway: _sway,
                       pace: random_range(0.018, 0.032) * choose(-1, 1), age: 0, life: GODS_PLAT_LIFE + irandom(GODS_PLAT_MORE), fire: 0, held: 0 };
            _l.home_d = _l.d;
            _l.home_y = _l.y;
            var _ok = false;
            for (var _i = 0; _i < array_length(_links) && !_ok; _i++) _ok = hops(_links[_i], _l);
            var _far = 400;
            for (var _i = 0; _i < array_length(plats) && _ok; _i++)
            {
                var _o = plats[_i];
                if (_o.pid != _pid) continue;
                if (clash(_l, _o)) _ok = false;
                _far = min(_far, point_distance(_l.home_d, _l.home_y, _o.home_d, _o.home_y));
            }
            if (!_ok) continue;
            var _good = _need ? _l.home_d + _half + random(110) : _far + random(160);
            if (_good > _most) { _most = _good; _best = _l; }
        }
        plat_t[_pid] = (play_t < 90) ? 9 : (_need ? 22 : 40 + irandom(100));
        if (!is_undefined(_best)) array_push(plats, _best);
    };

    /// True if two platforms would come too near each other, wherever they go.
    static clash = function(_a, _b)
    {
        var _w = _a.half + _b.half + 16 + ((_a.kind == "glide") ? _a.sway : 0) + ((_b.kind == "glide") ? _b.sway : 0);
        var _h = 56 + ((_a.kind == "lift") ? _a.sway : 0) + ((_b.kind == "lift") ? _b.sway : 0);
        return abs(_a.home_d - _b.home_d) < _w && abs(_a.home_y - _b.home_y) < _h;
    };

    /// How platform _l looks: 0 stone, 1 cracked ice, 2 gold.
    static plat_look = function(_l) { return (_l.kind == "plain") ? 0 : ((_l.kind == "crack") ? 1 : 2); };

    /// Platform _l falls into the chasm.
    static plat_falls = function(_l) { array_push(rubble, { x: from_side(_l.pid, _l.d), y: _l.y, vx: 0, vy: 0, ang: 0, turn: random_range(-1.4, 1.4), tile: -1, half: _l.half, look: plat_look(_l) }); };

    /// What a snake or a thing on player _pid's side lands on, on its way down from _from to _to: a platform, or
    /// ledge (its own ledge). undefined if nothing. _hw: half as wide as it is.
    static landing = function(_pid, _x, _hw, _from, _to)
    {
        // (At the end the loser has nothing left to stand on.)
        if (winner == 1 - _pid && end_t >= 40) return undefined;
        var _d = from_side(_pid, _x);
        if (_d - _hw < GODS_HOME && _from <= GODS_FLOOR + 0.5 && _to >= GODS_FLOOR) return ledge;
        for (var _i = 0; _i < array_length(plats); _i++)
        {
            var _l = plats[_i];
            if (_l.pid == _pid && holds(_l) && abs(_d - _l.d) < _l.half + _hw && _from <= _l.y + 0.5 && _to >= _l.y) return _l;
        }
        return undefined;
    };

    // ---------- Diamonds, mushrooms and cookies ----------

    /// A platform on player _pid's side that something can land on, _time steps from now, and stay for a while;
    /// undefined if none.
    static pick_plat = function(_pid, _time)
    {
        var _can = [], _all = linked(_pid);
        for (var _i = 1; _i < array_length(_all); _i++) if (holds(_all[_i]) && _all[_i].life - _all[_i].age > _time && _all[_i].kind != "crack") array_push(_can, _all[_i]);
        return (array_length(_can) > 0) ? _can[irandom(array_length(_can) - 1)] : undefined;
    };

    /// The platform on player _pid's side that a diamond goes to: any of them, but never the ledge. It stays long enough.
    static gem_plat = function(_pid)
    {
        var _time = GODS_GEM_FLY + 150, _good = linked(_pid), _can = [];
        for (var _i = 1; _i < array_length(_good); _i++) if (holds(_good[_i]) && _good[_i].life - _good[_i].age > _time && _good[_i].kind != "crack" && _good[_i].fire == 0) array_push(_can, _good[_i]);
        // (If none is good, any will do, cracked ice last; and if there's none at all, one comes.)
        for (var _k = 0; _k < 2 && array_length(_can) == 0; _k++) for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid == _pid && (plats[_i].kind != "crack" || _k == 1)) array_push(_can, plats[_i]);
        if (array_length(_can) == 0)
        {
            var _new = { pid: _pid, kind: "plain", d: 200, y: 470, home_d: 200, home_y: 470, half: 48, sway: 0, pace: 0, age: 0, life: GODS_PLAT_LIFE, fire: 0, held: 0 };
            array_push(plats, _new);
            array_push(_can, _new);
        }
        var _on = _can[irandom(array_length(_can) - 1)];
        _on.life = max(_on.life, _on.age + _time);
        return _on;
    };

    /// Diamond _g flies from where it is to a platform.
    static gem_flies = function(_g)
    {
        _g.on = gem_plat(_g.pid);
        _g.off = random_range(-1, 1) * (_g.on.half - 12);
        _g.from_x = _g.x;
        _g.from_y = _g.y;
        _g.age = 0;
    };

    /// The diamond of god _god jumps out of its gem, to one of the platforms on player _pid's side.
    static drop_gem = function(_pid, _god, _x, _y)
    {
        var _g = { kind: "gem", pid: _pid, god: _god, x: _x, y: _y, state: "fly", vy: 0, pull: 0, life: GODS_GEM_LIFE };
        gem_flies(_g);
        array_push(things, _g);
    };

    /// Now and then both sides get the same thing, at the same time.
    static step_items = function()
    {
        if (--item_t > 0) return;
        var _ons = [pick_plat(0, 330), pick_plat(1, 330)];
        if (is_undefined(_ons[0]) || is_undefined(_ons[1])) { item_t = 20; return; }
        for (var _i = 0; _i < 2; _i++) put_item(_i, item_next, _ons[_i]);
        sound("spring");
        item_next = (item_next == "pepper") ? "cookie" : "pepper";
        item_t = GODS_ITEM_EVERY;
    };

    /// A mushroom or a cookie (_kind) for player _pid, on platform _on.
    static put_item = function(_pid, _kind, _on)
    {
        var _off = random_range(-1, 1) * (_on.half - 14), _x = from_side(_pid, _on.d + _off);
        array_push(things, { kind: _kind, pid: _pid, god: 0, x: _x, y: _on.y - 10, on: _on, off: _off, state: "rest", age: 0, vy: 0, pull: 0, life: GODS_ITEM_LIFE });
        puff(_x, _on.y - 14, 14, item_colour(_kind), 2.4);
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
                    // (Its platform is gone, as when cracked ice broke: on to another one.)
                    if (_g.on.age >= _g.on.life && winner < 0) gem_flies(_g);
                    var _q = _g.age / GODS_GEM_FLY;
                    _g.x = lerp(_g.from_x, from_side(_g.pid, _g.on.d + _g.off), _q);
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
                    // (It goes with its platform.)
                    _g.x = from_side(_g.pid, _g.on.d + _g.off);
                    _g.y = _g.on.y - 10;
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
                    if (_g.kind == "gem") chime("glass"); else sound("squelch");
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
        array_push(_p.sack, _g.god);
        sound("gem");
        var _n = array_length(_p.sack), _all = _n + array_length(_p.gems);
        tell(_p, (_all == 1) ? "TAKE IT TO YOUR TREE!" : ((_all >= GODS_WIN) ? "TAKE THEM HOME!" : ((_n == 1) ? "IN THE SACK!" : string(_n) + " IN THE SACK!")), xmas_god_colour(_g.god), (_all == 1 || _all >= GODS_WIN) ? 90 : 55);
    };

    /// Where snake _p's sack is (its foot).
    static sack_x = function(_p) { return _p.x - _p.facing * 15; };

    static at_home = function(_p) { return _p.ground && _p.on == ledge && from_side(_p.pid, _p.x) < GODS_HOME; };

    /// Snake _p in its corner: what's in its sack goes onto the tree, one after another.
    static deliver = function(_p)
    {
        if (_p.unpack > 0) _p.unpack--;
        if (_p.unpack > 0 || array_length(_p.sack) == 0 || !at_home(_p) || array_length(_p.gems) >= GODS_WIN) return;
        _p.unpack = GODS_UNPACK;
        var _god = _p.sack[0];
        array_delete(_p.sack, 0, 1);
        hang(_p, _god);
        var _left = GODS_WIN - array_length(_p.gems);
        if (_left > 0) { tell(_p, (_left == 1) ? "ONE MORE!" : string(array_length(_p.gems)) + " OF " + string(GODS_WIN), xmas_god_colour(_god), 55); return; }
        won(_p);
    };

    /// A diamond of god _god flies from snake _p's sack to its tree.
    static hang = function(_p, _god)
    {
        array_push(flying, { pid: _p.pid, god: _god, x: sack_x(_p), y: _p.y - 22, slot: array_length(_p.gems), age: 0 });
        array_push(_p.gems, _god);
        sound("pop");
    };

    /// Snake _p has all its diamonds home.
    static won = function(_p)
    {
        winner = _p.pid;
        magic = [];
        vines = [];
        rain = [undefined, undefined];
        wrath = [undefined, undefined];
        for (var _i = 0; _i < array_length(plats); _i++) plats[_i].fire = 0;
        for (var _i = 0; _i < 4; _i++) { gods[_i].cast = 0; gods[_i].state = "awake"; }
        for (var _i = 0; _i < 2; _i++) { snakes[_i].tongue_t = 0; snakes[_i].tongue_len = 0; snakes[_i].parry_t = 0; ice_t[_i] = 0; dark_t[_i] = 0; }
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
            chime("boom");
            sound("smash");
            for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].pid == _lose.pid) plat_falls(plats[_i]);
            for (var _k = 0; _k < 3; _k++) puff(from_side(_lose.pid, 16 + _k * 32), GODS_FLOOR, 14, c_white, 3.6);
        }
        if (end_t > 60 && end_t mod 14 == 0) puff(from_side(winner, random_range(50, 480)), random_range(110, 420), 16, make_colour_hsv(irandom(255), 170, 255), 4);
        if (end_t < 200) return;
        phase = "over";
        award(snakes[winner].who);
    };

    // ---------- The snakes ----------

    static mouth_x = function(_p) { return _p.x + _p.facing * 17; };

    /// How thick snake _p's tongue is (1, or more with the pepper-mushroom).
    static tongue_size = function(_p) { return (_p.tongue_max > GODS_TONGUE) ? PEPPER_THICK : 1; };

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

        // It fell, or died: it flies back to its ledge.
        if (_p.out_t > 0)
        {
            _p.out_t--;
            var _q = 1 - _p.out_t / GODS_BACK;
            _q = _q * _q * (3 - 2 * _q);
            _p.x = lerp(_p.out_x, from_side(_p.pid, 58), _q);
            _p.y = lerp(_p.out_y, GODS_FLOOR - 12, _q) - dsin(180 * _q) * 90;
            if (_p.out_t mod 3 == 0) puff(_p.x, _p.y, 2, make_colour_rgb(190, 230, 255), 1.2);
            if (_p.out_t == 0) { _p.safe_t = GODS_SAFE; _p.fresh_t = GODS_SAFE; _p.ground = true; _p.facing = _p.side; _p.vy = 0; sound("bonk"); }
            body(_p);
            return;
        }
        if (_p.safe_t > 0) _p.safe_t--;
        if (_p.fresh_t > 0) _p.fresh_t--;
        if (_p.blown_t > 0) { _p.blown_t--; _playing = false; }
        if (_p.long_t > 0)
        {
            _p.long_t--;
            if (_p.long_t mod 9 == 0) puff(mouth_x(_p), _p.y + 5, 1, make_colour_rgb(255, 130 + irandom(80), 40), 1);
            if (_p.long_t == 0) sound("snap");
        }
        if (_p.high_t > 0 && --_p.high_t == 0) sound("snap");

        parry(_p, _playing && _in.parry, _in.right - _in.left);
        var _still = _p.parry_t > 0;

        // Running. (After Frost's powers the platforms are slippery.)
        var _dir = (_playing && !_still) ? _in.right - _in.left : 0, _slip = ice_t[_p.pid] > 0 && _p.ground && _p.on != ledge;
        if (_dir != 0)
        {
            _p.vx = clamp(_p.vx + _dir * (_slip ? 0.13 : 0.35) * (_p.ground ? 1 : 0.7), -3.3, 3.3);
            if (_p.tongue_t == 0) _p.facing = _dir;
        }
        else if (_p.ground && _p.blown_t == 0) _p.vx = approach(_p.vx, 0, _slip ? 0.035 : 0.4);

        // Jumping, and dropping through a platform.
        var _drop = false;
        if (_p.ground) { _p.coyote = 6; _p.parry_air = false; } else if (_p.coyote > 0) _p.coyote--;
        if (_playing && !_still && _in.jump_pressed) _p.buffer = 6; else if (_p.buffer > 0) _p.buffer--;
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

        // Moving. (Parrying it stops, and in the air it hangs there.)
        if (_still) { _p.vx = 0; _p.buffer = 0; _p.lift = false; }
        if (_still && !_p.ground) _p.vy = 0;
        else _p.vy = min(_p.vy + (_p.lift ? SNOW_LIFT : 0.45), 9);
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
                _p.on = _on;
                if (_on.kind == "crack" && _on.life - _on.age > GODS_CRUMBLE) { _on.life = _on.age + GODS_CRUMBLE; sound("snap"); puff(_p.x, _on.y, 6, make_colour_rgb(200, 240, 255), 2); }
                if (_was_air && _fall > 4) puff(_p.x, _on.y, 5, c_white, 1.6);
            }
        }
        if (_p.y > GODS_H + 30) { falls(_p); return; }
        if (_p.ground && burning(_p.on) && _p.fresh_t == 0 && winner < 0) { falls(_p, 2); return; }

        // The tongue: out, a moment there, and back. Then it rests a little.
        if (_p.tongue_cd > 0) _p.tongue_cd--;
        if (_playing && !_still && _in.tongue && _p.tongue_t == 0 && _p.tongue_cd == 0) { _p.tongue_t = 1; _p.tongue_cd = GODS_TONGUE_EVERY; _p.poked = false; _p.tongue_max = (_p.long_t > 0) ? PEPPER_REACH : GODS_TONGUE; sound("tongue"); }
        if (_p.tongue_t > 0)
        {
            var _k = ++_p.tongue_t;
            _p.tongue_len = _p.tongue_max * ((_k <= 7) ? _k / 7 : ((_k <= 11) ? 1 : max(0, 1 - (_k - 11) / 8)));
            _p.tongue_len = min(_p.tongue_len, tongue_room(_p));
            if (_k > 19) { _p.tongue_t = 0; _p.tongue_len = 0; }
        }
        if (_playing) { poke(_p); touch(_p); if (winner < 0) deliver(_p); }
        body(_p);
    };

    /// The parry, as in the levels: the shield is only before the snake (see covers). It can still turn to _dir as it begins.
    static parry = function(_p, _press, _dir)
    {
        if (_p.parry_cd > 0) _p.parry_cd--;
        if (_p.parry_safe > 0) _p.parry_safe--;
        if (_p.parry_flash > 0) _p.parry_flash--;
        if (_p.parry_t > 0)
        {
            _p.parry_t++;
            if (_p.parry_t == PARRY_WIND + 1) sound("guard");
            if (_p.parry_t > PARRY_WIND + PARRY_TIME)
            {
                _p.parry_t = 0;
                _p.parry_cd = PARRY_CD;
                if (_p.parried) _p.parry_safe = PARRY_SAFE;
                _p.parried = false;
            }
        }
        if (!_press || _p.parry_t > 0 || _p.parry_cd > 0 || (!_p.ground && _p.parry_air)) return;
        _p.parry_t = 1;
        _p.parried = false;
        if (_dir != 0) _p.facing = _dir;
        if (!_p.ground) _p.parry_air = true;
        let_go(_p);
        _p.tongue_t = 0;
        _p.tongue_len = 0;
    };

    static shield_up = function(_p) { return _p.parry_t > PARRY_WIND; };

    /// True if snake _p's shield is up and stops what comes from (_x, _y).
    static covers = function(_p, _x, _y)
    {
        if (!shield_up(_p)) return false;
        return abs(angle_difference(point_direction(_p.x, _p.y - 4, _x, _y), (_p.facing > 0) ? 0 : 180)) <= GODS_PARRY_ARC + GODS_PARRY_SLACK;
    };

    /// Snake _p fell into the chasm, or what furious god _god did killed it. (-1: the chasm.)
    static falls = function(_p, _god = -1)
    {
        static _words = ["FROZEN SOLID!", "ALL TANGLED UP!", "WELL DONE!", "STARSTRUCK!"];
        let_go(_p);
        _p.tongue_t = 0;
        _p.tongue_len = 0;
        _p.vx = 0;
        _p.vy = 0;
        _p.buffer = 0;
        _p.blown_t = 0;
        _p.lift = false;
        _p.parry_t = 0;
        _p.ground = false;
        show_death(_p.x, _p.y, _p.sack, _god);
        if (winner == 1 - _p.pid) { _p.gone = true; return; }
        // (What it ate is lost.)
        _p.long_t = 0;
        _p.high_t = 0;
        _p.out_t = GODS_BACK;
        _p.out_x = _p.x;
        _p.out_y = _p.y;
        var _n = array_length(_p.sack);
        _p.sack = [];
        tell(_p, (_n == 0) ? ((_god < 0) ? "WHOOPS!" : _words[_god]) : ((_n == 1) ? "THE DIAMOND IS GONE!" : "THE DIAMONDS ARE GONE!"), make_colour_rgb(255, 150, 120), 80);
    };

    /// What is seen and heard when a snake dies at (_x, _y), with _sack in its sack. (_god: see falls.)
    static show_death = function(_x, _y, _sack, _god)
    {
        _y = min(_y, GODS_H - 6);
        sound("die");
        puff(_x, _y, 24, (_god < 0) ? make_colour_rgb(190, 230, 255) : xmas_god_colour(_god), 4);
        for (var _i = 0; _i < array_length(_sack); _i++) puff(_x, _y, 10, xmas_god_colour(_sack[_i]), 5);
        if (array_length(_sack) > 0) chime("glass");
    };

    /// The body follows like a rope, and lies on the platforms (as update_body in obj_player); in a parry it's a shield.
    static body = function(_p)
    {
        var _px = _p.x - _p.facing * 9, _py = _p.y + 5, _n = array_length(_p.segs);
        if (_p.parry_t > 0)
        {
            var _k = shield_up(_p) ? 1 : 1 / max(1, PARRY_WIND + 1 - _p.parry_t);
            for (var _i = 0; _i < _n; _i++)
            {
                var _a = ((_p.facing > 0) ? 0 : 180) - _p.facing * GODS_PARRY_ARC * (1 - 2 * _i / (_n - 1)), _s = _p.segs[_i];
                _s[@ 0] = lerp(_s[0], _p.x + lengthdir_x(24, _a), _k);
                _s[@ 1] = lerp(_s[1], _p.y - 4 + lengthdir_y(24, _a), _k);
            }
            return;
        }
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
        var _jx = random_range(-_j, _j), _jy = random_range(-_j, _j);
        draw_field(matrix_multiply(matrix_build(_jx, _jy, 0, 0, 0, 0, _s, _s, 1), _m), matrix_multiply(matrix_build(_jx, _jy, 0, 0, 0, 0, 640 / 960, 640 / 960, 1), _m));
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
            body_text(320, 170, "Tongue the gem of a sleeping god, and carry the diamond home to your Christmas tree!", c_white, fa_center);
        }
        else if (winner >= 0) { if (end_t > 60) xmas_rainbow_text(320, 104, "SLEEP IN HEAVENLY PIECES!", 0.8); }
        else if (!is_undefined(wrath[0]) || !is_undefined(wrath[1]))
        {
            for (var _i = 0; _i < 2; _i++) if (!is_undefined(wrath[_i])) draw_wrath(_i);
        }
        else if (play_t < 110) hud_text(320, 60, "THE GODS ARE AWAKE!", 0.8, fa_center, make_colour_rgb(255, 210, 90), min(1, (110 - play_t) / 20));
    };

    /// All there is on the stage. _world is the matrix for its 1200 x 675, and _far for what was painted for 960 x 540: the
    /// sky and the mist.
    static draw_field = function(_world, _far)
    {
        matrix_set(matrix_world, _far);
        draw_back();
        matrix_set(matrix_world, _world);
        draw_rubble();
        draw_column();
        for (var _i = 0; _i < 2; _i++) draw_home(_i);
        draw_floor();
        for (var _i = 0; _i < array_length(plats); _i++) draw_plat(plats[_i]);
        for (var _i = 0; _i < array_length(plats); _i++) if (plats[_i].fire > GODS_BURN - GODS_BEAM) draw_beam(plats[_i]);
        for (var _i = 0; _i < array_length(vines); _i++) draw_vine(vines[_i]);
        for (var _i = 0; _i < array_length(things); _i++) draw_thing(things[_i]);
        for (var _i = 0; _i < 2; _i++) draw_snake(snakes[_i]);
        for (var _i = 0; _i < 2; _i++) if (dark_t[_i] > 0) draw_dark(_i);
        for (var _i = 0; _i < array_length(magic); _i++) draw_flying(magic[_i]);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(_b.life / _b.full);
            draw_circle(_b.x, _b.y, _b.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        matrix_set(matrix_world, _far);
        draw_mist();
        matrix_set(matrix_world, _world);
        for (var _i = 0; _i < array_length(flying); _i++)
        {
            var _f = flying[_i], _q = _f.age / WORD_FLY, _to = slot_at(_f.pid, _f.slot);
            _q = _q * _q * (3 - 2 * _q);
            draw_gem(lerp(_f.x, _to[0], _q), lerp(_f.y, _to[1], _q) - dsin(180 * _q) * 50, _f.god, 1 - 0.3 * _q);
        }
        for (var _i = 0; _i < 2; _i++) draw_note(snakes[_i]);
    };

    /// Which god is furious on player _pid's side, and what it's up to.
    static draw_wrath = function(_pid)
    {
        static _names = ["FROST", "HOLLY", "YULE", "NIGHT"], _songs = ["LET IT SNOW!", "DECK THE HALLS!", "CHESTNUTS ROASTING!", "SILENT NIGHT!"];
        var _w = wrath[_pid], _a = min(1, _w.t / 8, (GODS_WRATH + 50 - _w.t) / 15), _x = (_pid == 0) ? 160 : 480;
        hud_text(_x, 62, _names[_w.god] + " IS FURIOUS!", 0.5, fa_center, make_colour_rgb(255, 130, 110), _a);
        if (_w.t > 26) hud_text(_x, 80, _songs[_w.god], min(0.72, 10.4 / string_length(_songs[_w.god])) + max(0, 34 - _w.t) * 0.03, fa_center, xmas_god_colour(_w.god), _a);
    };

    /// The night over the mountains, with northern lights, and the chasm.
    static draw_back = function()
    {
        var _c1 = make_colour_rgb(10, 10, 40), _c2 = make_colour_rgb(44, 48, 120);
        draw_rectangle_colour(-8, -8, 960 + 8, 540 + 8, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 70; _i++)
        {
            draw_set_alpha(0.25 + 0.4 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
            draw_circle((_i * 97.3) mod 960, (_i * 53.7) mod 320, (_i mod 7 == 0) ? 1.8 : 1, false);
        }
        draw_set_alpha(1);
        gpu_set_blendmode(bm_add);
        static _auroras = [[90, 70, 0.011, make_colour_rgb(40, 220, 150)], [140, 90, 0.008, make_colour_rgb(60, 130, 240)], [60, 60, 0.014, make_colour_rgb(170, 70, 220)]];
        for (var _k = 0; _k < 3; _k++)
        {
            var _a = _auroras[_k];
            draw_primitive_begin(pr_trianglestrip);
            for (var _x = -10; _x <= 960 + 30; _x += 30)
            {
                var _y = _a[0] + sin(_x * _a[2] + t * 0.007 + _k * 2) * 34 + sin(_x * 0.023 - t * 0.01) * 9, _b = 0.16 + 0.1 * sin(_x * 0.017 + t * 0.016 + _k);
                draw_vertex_colour(_x, _y - _a[1], _a[3], 0);
                draw_vertex_colour(_x, _y + 34, _a[3], _b);
            }
            draw_primitive_end();
            draw_primitive_begin(pr_trianglestrip);
            for (var _x = -10; _x <= 960 + 30; _x += 30)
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
        draw_vertex_colour(960 + 8, 372, _deep, 0);
        draw_vertex_colour(-8, 462, _deep, 1);
        draw_vertex_colour(960 + 8, 462, _deep, 1);
        draw_vertex_colour(-8, 540 + 8, _deep, 1);
        draw_vertex_colour(960 + 8, 540 + 8, _deep, 1);
        draw_primitive_end();
        // Snow, falling gently.
        draw_set_colour(c_white);
        draw_set_alpha(0.45);
        for (var _i = 0; _i < 44; _i++) draw_circle((_i * 71.9 + sin(t * 0.01 + _i) * 24 + 960) mod 960, (_i * 47.3 + t * (0.4 + (_i mod 4) * 0.15)) mod 540, 1 + (_i mod 3) * 0.6, false);
        draw_set_alpha(1);
        for (var _k = -1; _k <= 1; _k += 2) xmas_lights(960 / 2 + _k * 500, 52, 960 / 2 + _k * 46, 78, 24, 15, 4);
    };

    /// The mist of the chasm, over all that falls into it.
    static draw_mist = function()
    {
        var _c = make_colour_rgb(70, 120, 220);
        gpu_set_blendmode(bm_add);
        for (var _i = 0; _i < 9; _i++)
        {
            var _x = (_i * 131 + t * (0.25 + (_i mod 3) * 0.12)) mod (960 + 300) - 150;
            draw_set_alpha(0.22 + 0.08 * sin(t * 0.02 + _i));
            draw_ellipse_colour(_x - 150, 540 - 34 + (_i mod 3) * 8, _x + 150, 540 + 40, _c, c_black, false);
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
            var _w = undefined;
            for (var _j = 0; _j < 2; _j++) if (!is_undefined(wrath[_j]) && wrath[_j].god == _k) _w = wrath[_j];
            var _wild = !is_undefined(_w) && _w.t < GODS_WRATH + 20;
            var _eyes = _wild ? 3 : (asleep(_g) ? 0 : ((_g.state == "yawn") ? 1 : 2)), _stir = asleep(_g) && _g.t < GODS_STIR;
            var _x = _mid + dsin(_ang) * GODS_OUT + _jx + (_stir ? sin(t * 1.4) * 1.8 : 0), _y = head_y + ((_g.state == "yawn") ? sin(t * 0.12) * 2 : 0);
            if (_wild) { _x += sin(t * 1.7 + _k) * 1.5; if (t mod 9 == 0 && _near > -0.3 && !paused) puff(_x + choose(-40, 40), _y - 6, 2, make_colour_rgb(236, 226, 240), 2); }
            var _light = 178 + 77 * clamp(_near + 1, 0, 1), _col = make_colour_rgb(_light, _light, _light);
            if (_g.state == "hit" && (t div 4) mod 2 == 0) _col = make_colour_rgb(255, 130, 130);
            xmas_draw_god(_k, _eyes, _x, _y, _ang, 1 + 0.05 * _near, _col, asleep(_g) ? 1 + 0.018 * sin(t * 0.06 + _k) : 1);
            if (_near < -0.3) continue;
            var _way = (abs(_near) > 0.5) ? 0 : sign(dsin(_ang));
            if (asleep(_g)) draw_sleep(_k, _x + _way * 52, _y - 40, _stir);
            if (_way == 0 || turn_t > 0 || winner >= 0 || phase != "go") continue;
            if (!is_undefined(_w) && _w.t < GODS_WRATH)
            {
                var _q = _w.t / GODS_WRATH, _gx = gem_x((_way < 0) ? 0 : 1);
                gpu_set_blendmode(bm_add);
                draw_set_alpha(0.6 + 0.4 * abs(sin(t * 0.5)));
                draw_circle_colour(_gx, gem_y(), 20 + 90 * _q, xmas_god_colour(_k), c_black, false);
                draw_circle_colour(_gx, gem_y(), 10 + 24 * _q, c_white, c_black, false);
                draw_set_alpha(1);
                gpu_set_blendmode(bm_normal);
            }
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

    /// Magic on its way: a breath, an icicle or a falling star.
    static draw_flying = function(_m)
    {
        var _c = xmas_god_colour(_m.god);
        if (_m.back || _m.kind == "star")
        {
            // A tail behind it.
            var _a = point_direction(0, 0, _m.vx, _m.vy);
            gpu_set_blendmode(bm_add);
            for (var _i = 1; _i <= 5; _i++)
            {
                draw_set_alpha(0.5 - _i * 0.08);
                draw_circle_colour(_m.x - lengthdir_x(_i * 11, _a), _m.y - lengthdir_y(_i * 11, _a), 22 - _i * 3, _m.back ? merge_colour(_c, c_white, 0.4) : _c, c_black, false);
            }
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        if (_m.kind != "icicle" || _m.back) { draw_magic(_m.god, _m.x, _m.y, 1, _m.age * 7); return; }
        var _x = _m.x + ((_m.wait > 0) ? sin(_m.age * 1.5) * 1.5 : 0), _q = min(1, _m.age / 14);
        if (_m.wait > 0)
        {
            // Where it's going to fall.
            draw_set_alpha(0.16 + 0.1 * sin(_m.age * 0.4));
            draw_rectangle_colour(_x - 8, _m.y + 20, _x + 8, GODS_H, _c, _c, c_black, c_black, false);
            draw_set_alpha(1);
        }
        draw_set_colour(make_colour_rgb(24, 60, 120));
        draw_triangle(_x - 14 * _q, _m.y - 26, _x + 14 * _q, _m.y - 26, _x, _m.y - 26 + 58 * _q, false);
        draw_set_colour(make_colour_rgb(140, 214, 250));
        draw_triangle(_x - 11 * _q, _m.y - 24, _x + 11 * _q, _m.y - 24, _x, _m.y - 24 + 50 * _q, false);
        draw_set_colour(c_white);
        draw_triangle(_x - 7 * _q, _m.y - 22, _x - 1 * _q, _m.y - 22, _x - 2 * _q, _m.y - 22 + 32 * _q, false);
    };

    static draw_vine = function(_v)
    {
        var _y = vine_top(_v);
        if (_v.t < GODS_VINE_WARN)
        {
            // Where it's going to come up.
            draw_set_alpha(0.14 + 0.1 * sin(_v.t * 0.4));
            draw_rectangle_colour(_v.x - 14, _v.high, _v.x + 14, GODS_H, c_black, c_black, xmas_god_colour(1), xmas_god_colour(1), false);
            draw_set_alpha(1);
            return;
        }
        var _x = _v.x + sin(t * 0.08 + _v.high) * 1.5;
        for (var _k = _y + 40; _k < GODS_H + 10; _k += 48) draw_sprite_part(spr_xmas_godvine, 0, 0, 56, 44, 48, _x - 22, _k);
        draw_sprite_part(spr_xmas_godvine, 0, 0, 0, 44, 56, _x - 22, _y - 16);
    };

    /// The dark on player _pid's side: only near its snake, its ledge, a sleeping god's gem and what lies about can
    /// anything be seen.
    static draw_dark = function(_pid)
    {
        var _p = snakes[_pid], _fade = 0.95 * min(1, dark_t[_pid] / 30, (GODS_DARK - dark_t[_pid]) / 30), _c = make_colour_rgb(4, 3, 20), _edge = GODS_W / 2 - GODS_PILLAR;
        var _lights = [[_p.x, _p.y - 6, 80, 180], [from_side(_pid, 48), GODS_FLOOR - 40, 40, 150]];
        if (turn_t == 0 && asleep(gods[god_of(_pid)])) array_push(_lights, [gem_x(_pid), gem_y(), 24, 90]);
        for (var _i = 0; _i < array_length(things); _i++) if (things[_i].pid == _pid) array_push(_lights, [things[_i].x, things[_i].y, 16, 70]);
        var _n = array_length(_lights), _above = array_create(21, 0), _row = array_create(21, 0);
        for (var _r = 0; _r <= 24; _r++)
        {
            var _y = _r * 30 - 15;
            for (var _k = 0; _k <= 20; _k++)
            {
                var _d = _k * _edge / 20, _x = from_side(_pid, _d), _a = min(1, (_edge - _d) / 80);
                for (var _i = 0; _i < _n; _i++) { var _l = _lights[_i]; _a = min(_a, clamp((point_distance(_x, _y, _l[0], _l[1]) - _l[2]) / (_l[3] - _l[2]), 0, 1)); }
                _row[_k] = _a * _fade;
            }
            if (_r > 0)
            {
                draw_primitive_begin(pr_trianglestrip);
                for (var _k = 0; _k <= 20; _k++)
                {
                    var _x = from_side(_pid, (_k == 0) ? -8 : _k * _edge / 20);
                    draw_vertex_colour(_x, _y - 30, _c, _above[_k]);
                    draw_vertex_colour(_x, _y, _c, _row[_k]);
                }
                draw_primitive_end();
            }
            var _swap = _above;
            _above = _row;
            _row = _swap;
        }
    };

    static draw_rubble = function()
    {
        for (var _i = 0; _i < array_length(rubble); _i++)
        {
            var _r = rubble[_i];
            if (_r.tile < 0) { draw_slab(_r.look, _r.x, _r.y, _r.half, 1, _r.ang); continue; }
            var _ox = _r.x + lengthdir_x(16, _r.ang + 180), _oy = _r.y + lengthdir_y(16, _r.ang + 180);
            draw_sprite_general(spr_xmas_tiles, 0, 32, 0, 32, 32, _ox, _oy, 1, 1, _r.ang, c_white, c_white, c_white, c_white, 1);
            draw_sprite_general(spr_xmas_tiles, 0, 192, 0, 32, 32, _ox + lengthdir_x(32, _r.ang - 90), _oy + lengthdir_y(32, _r.ang - 90), 1, 1, _r.ang, c_white, c_white, c_white, c_white, 1);
        }
    };

    /// The floor, before it falls.
    static draw_floor = function()
    {
        if (phase != "ready") return;
        for (var _c = 0; _c < floor_cols; _c++)
        {
            if (t >= floor_falls(_c)) continue;
            var _j = (t > 14) ? sin(t * 1.7 + _c * 2) * min(2.4, (t - 14) * 0.08) : 0;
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
        static _spots = [[-32, 32], [32, 32], [-21, 69], [20, 71], [0, 124]];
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
        // (An arrow: there's something in the sack for it.)
        if (array_length(_p.sack) > 0 && winner < 0 && !at_home(_p))
        {
            var _ay = _y - 164 + sin(t * 0.13) * 5, _ax = from_side(_pid, 44);
            draw_set_colour(make_colour_rgb(42, 26, 48));
            draw_triangle(_ax - 17, _ay - 3, _ax + 17, _ay - 3, _ax, _ay + 20, false);
            draw_set_colour(xmas_god_colour(_p.sack[0]));
            draw_triangle(_ax - 12, _ay, _ax + 12, _ay, _ax, _ay + 16, false);
            draw_set_colour(c_white);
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

    /// A platform that looks like _look (see plat_look) and is _half wide on both sides; the middle of its top is at (_x, _y).
    static draw_slab = function(_look, _x, _y, _half, _scale = 1, _ang = 0, _col = c_white, _alpha = 1)
    {
        var _n = _half div 16 - 1;
        for (var _i = -1; _i <= _n; _i++)
        {
            // An end, the pieces between, and the other end.
            var _w = (_i < 0 || _i == _n) ? 24 : 32, _from = (_i < 0) ? 0 : ((_i == _n) ? 56 : 24);
            var _ox = ((_i < 0) ? -_half - 8 : -_half + 16 + _i * 32) * _scale, _oy = -7 * _scale;
            draw_sprite_general(spr_xmas_godslab, 0, _from, _look * 40, _w, 40, _x + lengthdir_x(_ox, _ang) + lengthdir_x(_oy, _ang - 90), _y + lengthdir_y(_ox, _ang) + lengthdir_y(_oy, _ang - 90),
                                _scale, _scale, _ang, _col, _col, _col, _col, _alpha);
        }
    };

    /// The fire that comes out of the sky onto platform _l: first a thin ray that shows where, then the beam.
    static draw_beam = function(_l)
    {
        if (winner >= 0) return;
        var _x = from_side(_l.pid, _l.d), _left = _l.fire - GODS_BURN, _w = beam_half(_l), _y = _l.y + 2;
        static _reds = [make_colour_rgb(255, 60, 10), make_colour_rgb(255, 140, 30), make_colour_rgb(255, 240, 180)];
        gpu_set_blendmode(bm_add);
        if (_left > 6)
        {
            draw_set_alpha((0.25 + 0.15 * sin(t * 0.6)) * min(1, (GODS_SMOKE + 14 - _left) / 12));
            draw_glow(_x, 10, _reds[1], -20, _y);
            draw_set_alpha(0.7);
            draw_ellipse_colour(_x - 90, -44, _x + 90, 44, _reds[1], c_black, false);
        }
        else
        {
            // (On its way down.)
            if (_left > 0) { _w = min(_l.half, 44); _y = lerp(_y, -20, _left / 7); }
            _w *= 1 + 0.08 * sin(t * 1.9);
            draw_set_alpha(0.9);
            draw_glow(_x, _w * 1.5, _reds[0], -20, _y);
            draw_glow(_x, _w, _reds[1], -20, _y);
            draw_glow(_x + sin(t * 1.3) * 2, _w * 0.5, _reds[2], -20, _y);
            draw_ellipse_colour(_x - _w * 2.2, _y - 30, _x + _w * 2.2, _y + 30, _reds[1], c_black, false);
        }
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
    };

    /// Light from _y1 down to _y2, brightest at _x and gone _w to each side. (With bm_add.)
    static draw_glow = function(_x, _w, _col, _y1, _y2)
    {
        draw_rectangle_colour(_x - _w, _y1, _x, _y2, c_black, _col, _col, c_black, false);
        draw_rectangle_colour(_x, _y1, _x + _w, _y2, _col, c_black, c_black, _col, false);
    };

    static draw_plat = function(_l)
    {
        if (winner == 1 - _l.pid && end_t >= 40) return;
        var _x = from_side(_l.pid, _l.d), _in = min(1, _l.age / GODS_PLAT_POP), _a = _in, _dy = 0, _col = c_white;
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
            draw_ellipse_colour(_x - _l.half - 28, _l.y - 26, _x + _l.half + 28, _l.y + 50, make_colour_rgb(140, 210, 255), c_black, false);
            draw_set_alpha(1);
            gpu_set_blendmode(bm_normal);
        }
        if (_l.fire > 0) _col = merge_colour(c_white, make_colour_rgb(255, 120, 70), burning(_l) ? 0.7 : 0.7 * max(0, 1 - (_l.fire - GODS_BURN) / GODS_SMOKE));
        draw_slab(plat_look(_l), _x, _l.y + _dy, _l.half, 0.6 + 0.4 * _in, 0, _col, _a);
        if (ice_t[_l.pid] > 0 && (ice_t[_l.pid] > 60 || (ice_t[_l.pid] div 6) mod 2 == 0))
        {
            // Ice all over it.
            draw_set_alpha(0.75 * _in);
            draw_roundrect_colour_ext(_x - _l.half - 6, _l.y - 4, _x + _l.half + 6, _l.y + 9, 8, 8, c_white, make_colour_rgb(90, 190, 255), false);
            draw_set_alpha(_in);
            draw_line_width(_x - _l.half + 4, _l.y - 1, _x + _l.half * 0.2, _l.y - 1, 2);
            draw_set_alpha(1);
        }
        if (!burning(_l)) return;
        var _full = min(1, (GODS_BURN - _l.fire) / 16, _l.fire / 24);
        gpu_set_blendmode(bm_add);
        draw_set_alpha(0.55 * _full);
        draw_ellipse_colour(_x - _l.half - 34, _l.y - 60, _x + _l.half + 34, _l.y + 34, make_colour_rgb(255, 120, 30), c_black, false);
        draw_set_alpha(1);
        gpu_set_blendmode(bm_normal);
        for (var _k = -_l.half + 8; _k < _l.half; _k += 15)
        {
            var _h = (0.72 + 0.24 * sin(t * 0.31 + _k * 1.3) + 0.12 * sin(t * 0.53 + _k)) * _full;
            draw_sprite_part_ext(spr_xmas_godmagic, 0, 80, 0, 40, 40, _x + _k - 17, _l.y + 4 - 40 * _h, 0.85, _h, c_white, 1);
        }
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

    /// The sack on snake _p's back: the more there is in it, the bigger. The last three diamonds look out at the top.
    static draw_sack = function(_p, _alpha)
    {
        var _n = array_length(_p.sack), _s = 0.6 + 0.07 * min(_n, 6), _x = sack_x(_p), _y = _p.y + 6;
        var _ang = _p.facing * 12 - clamp(_p.vx * 3, -9, 9) + ((abs(_p.vx) > 0.3 && _p.ground) ? sin(t * 0.4) * 4 : 0);
        for (var _i = 0; _i < min(_n, 3); _i++)
        {
            var _up = (40 + ((_i == 1) ? 5 : 0)) * _s, _side = ((_i == 1) ? 0 : (_i - 1) * 9) * _s;
            if (_n == 1) { _up = 43 * _s; _side = 0; }
            draw_sprite_ext(spr_xmas_diamond, 0, _x + lengthdir_x(_up, _ang + 90) + lengthdir_x(_side, _ang), _y + lengthdir_y(_up, _ang + 90) + lengthdir_y(_side, _ang), 0.55, 0.55, _ang + (_i - 1) * -14, xmas_god_colour(_p.sack[_n - 1 - _i]), _alpha);
        }
        draw_sprite_ext(spr_xmas_sack, 0, _x, _y, _s, _s, _ang, c_white, _alpha);
    };

    /// Snake _p, as obj_player draws itself.
    static draw_snake = function(_p)
    {
        if (_p.gone) return;
        var _sn = obj_game.xmas.snakes[_p.who], _n = array_length(_p.segs);
        var _moving = abs(_p.vx) > 0.3 && _p.ground, _shield = _p.parry_t > 0;
        var _f = (_p.blink > 0) ? 1 : 0;
        if (_p.tongue_t > 0 || winner == _p.pid) _f = 2; else if (winner >= 0 || _p.out_t > 0 || _p.blown_t > 0) _f = 3;
        var _al = (_p.fresh_t > 0 && (_p.fresh_t div 5) mod 2 == 0) ? 0.4 : 1;
        // (In a parry the tail is in front of the head, and of the sack.)
        if (_shield) draw_sack(_p, _al);
        if (_shield) draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3, _p.facing, 1, 0, c_white, _al);
        for (var _k = _n; _k >= 1; _k--)
        {
            var _q = _p.segs[_k - 1], _tail = _k == _n;
            var _s = 1 - _k / (_n + 2) * 0.45 + (_tail ? 0.2 : 0);
            draw_sprite_ext(_tail ? _sn.tail : _sn.body, 0, _q[0], _q[1] + (_moving ? sin(t * 0.35 + _k * 1.1) * 1.5 : 0), _s, _s, 0, c_white, _al);
        }
        if (!_shield) draw_sack(_p, _al);
        if (!_shield) draw_sprite_ext(_sn.head, _f, _p.x, _p.y - 3 + (_moving ? sin(t * 0.4) : 0), _p.facing, 1, _p.out_t * 20 + _p.blown_t * 22 * _p.side, c_white, _al);
        // The shield's glow, a half circle before the snake. (It flickers in the safe time after it.)
        if (shield_up(_p) || (_p.parry_safe > 0 && (t div 3) mod 2 == 0))
        {
            draw_set_colour((_p.parry_flash > 0) ? c_white : make_colour_rgb(170, 230, 255));
            draw_set_alpha((_p.parry_flash > 0) ? 0.9 : 0.55);
            var _front = (_p.facing > 0) ? 0 : 180;
            for (var _a = -GODS_PARRY_ARC; _a < GODS_PARRY_ARC; _a += 10)
                draw_line_width(_p.x + lengthdir_x(33, _front + _a), _p.y - 4 + lengthdir_y(33, _front + _a), _p.x + lengthdir_x(33, _front + _a + 10), _p.y - 4 + lengthdir_y(33, _front + _a + 10), 2);
            draw_set_alpha(1);
        }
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
        if (_p.note_t == 0 && winner < 0) hud_text(_p.x, max(2, _by - 18), label(_p.pid), 0.5, fa_center, _sn.colour);
    };

    /// What snake _p says, over its head.
    static draw_note = function(_p)
    {
        if (_p.note_t <= 0) return;
        var _w = string_length(_p.note) * 9.4;
        // (On its own side of the column.)
        hud_text(from_side(_p.pid, clamp(from_side(_p.pid, _p.x), _w + 4, GODS_W / 2 - GODS_PILLAR - _w)), clamp(_p.y - 70 - ((_p.high_t > 0) ? 10 : 0), 50, GODS_H - 60), _p.note, 0.65, fa_center, _p.note_col, min(1, _p.note_t / 15));
    };

    /// Player _p's name, and its diamonds (640 x 360).
    static draw_score = function(_p)
    {
        var _sn = obj_game.xmas.snakes[_p.who], _left = _p.pid == 0;
        hud_text(_left ? 8 : 632, 4, _left ? label(0) + " " + _sn.name : _sn.name + " " + label(1), 0.42, _left ? fa_left : fa_right, _sn.colour);
        for (var _i = 0; _i < GODS_WIN; _i++)
        {
            // (Those in the sack come and go: they aren't safe yet.)
            var _x = _left ? 14 + _i * 14 : 626 - _i * 14, _n = array_length(_p.gems), _have = _i < _n, _carried = !_have && _i - _n < array_length(_p.sack);
            draw_sprite_ext(spr_xmas_diamond, 0, _x, 29, 0.46, 0.46, 0, make_colour_rgb(40, 48, 100), 0.8);
            if (_have || _carried) draw_sprite_ext(spr_xmas_diamond, 0, _x, 29, 0.46, 0.46, 0, xmas_god_colour(_have ? _p.gems[_i] : _p.sack[_i - _n]), _have ? 1 : 0.45 + 0.25 * sin(t * 0.13));
        }
    };

    static draw_over = function()
    {
        if (!draw_results(obj_game.xmas.snakes[snakes[winner].who].name + " WINS!", "REMATCH", tally())) return;
        for (var _i = 0; _i < 2; _i++) draw_result(_i, snakes[_i].who, winner == _i, true, string(array_length(snakes[_i].gems)) + " OUT OF " + string(GODS_WIN));
    };
}
