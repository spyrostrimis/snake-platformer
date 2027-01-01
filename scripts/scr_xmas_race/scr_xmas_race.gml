/// DOWNHILL HISS: the snowboard race of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on
/// one PC (on two PCs: see scr_xmas_race_net; against the computer: see scr_xmas_race_cpu). Seen from above, down the screen; the screen splits
/// left and right, one half a snake.
/// It looks like Winter Wonderland: the game's own snakes, night sky, mountains, ground and trees.
///
/// The whole race is one struct, obj_game.xmas.race (HissRace), played while obj_game's state is
/// "xrace". Nothing of it is in a room: it moves its own things and draws them over the screen.
/// In the race x is 0 in the middle of the slope, and y grows down it (RACE_LEN is the finish).
///
/// Turn with Left / Right; Down tucks (faster, but turns less); Jump hops over logs and rocks, and in
/// the air off a ramp does a trick; Parry puts the tail in the snow: it brakes, and throws snow back at
/// the other snake; Tongue uses a present:
///     0 a snowball that chases the other snake (a jump at the right moment dodges it)
///     1 a gust of speed
///     2 a blizzard, straight down or up the slope to the other snake: it slows it down
/// A present's colour tells what's in it (spr_xmas_racegift), and every row has one of each: choose.
#macro RACE_LEN 19000           // how long the slope is (a bit over a minute)
#macro RACE_SIDE 176            // half the width of the slope; deep snow after it
#macro RACE_EDGE 194            // no snake gets further out than this
#macro RACE_VIEW_W 400          // what each half shows of the slope (320 x 360 of the HUD's units; see view_w)
#macro RACE_VIEW_H 450
#macro RACE_HORIZON 47         // the sky and the mountains take this much of the top of the view: down to where the candy cane between the halves starts
#macro RACE_BACK 100            // how much of the slope behind a snake it sees
#macro RACE_TAPE 43             // half the width of the tape before a ramp...
#macro RACE_TAPE_UP 58          // ... and how far before it that is
#macro RACE_LOG 0.88           // the logs' size...
#macro RACE_LOG_STEP 131        // ... and how far apart they lie in a row: a snake fits through between two of them
#macro RACE_ROW 200             // the things on the slope are kept in rows this high
#macro RACE_BASE 5.0            // speed straight down
#macro RACE_TUCK 6.3            // ... tucked
#macro RACE_BOOST 8.4           // ... boosted
#macro RACE_TRICK 28            // steps a trick takes
#macro RACE_GATE 45             // steps of boost a gate gives
#macro RACE_BRAKE 0.8           // the tail in the snow: this much of the speed is left...
#macro RACE_BRAKE_WAIT 120      // ... and steps until it can be done again
#macro RACE_TAIL_UP 12          // steps the tail swings up, before it dives into the snow...
#macro RACE_TAIL_IN 24          // ... and steps it stays in it
#macro RACE_HIT 30              // steps a snake that was hit has no control
#macro RACE_FACE 30             // steps the snow it throws covers the other snake's view
#macro RACE_BALL_FAR 1000       // a snowball reaches this far (20 is 1 m on the screen, so 50 m)
#macro RACE_BLIZ_W (RACE_VIEW_W / 3)    // how wide a blizzard is
#macro RACE_BLIZ_SLOW 0.4       // it leaves this much of the speed...
#macro RACE_BLIZ_TIME 180       // ... for so many steps
#macro RACE_WAIT 900            // steps the second snake still has once the first is down
#macro RACE_PARTY 130           // the winner's lap is round a spot this far after the finish...
#macro RACE_CHEER 180           // ... and it cheers there for at least so many steps before the results come

/// Starts a race (obj_game), from its card (_learn: first it shows how it's played) or for another go.
function xmas_race_start(_learn = false)
{
    with (obj_game)
    {
        xmas_race_free();
        xmas.race = xmas_cpu_on() ? new HissRaceCpu(character, xmas.cpu, irandom(1000000)) : new HissRace(character, irandom(1000000));
        if (_learn) xmas.race.howto = xmas_race_howto(character, 0);
        state = "xrace";
        stop_music();       // (its song comes at GO: see step_song)
    }
}

/// Frees what the last race made.
function xmas_race_free()
{
    with (obj_game)
    {
        if (is_undefined(xmas.race)) return;
        xmas_howto_end(xmas.race);
        for (var _i = 0; _i < 2; _i++) if (surface_exists(xmas.race.surf[_i])) surface_free(xmas.race.surf[_i]);
        xmas.race = undefined;
    }
}

/// One step of the state "xrace" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_race_step(_menu, _pause)
{
    if (!is_undefined(xmas_event_online())) xmas_race_net_step(_menu, _pause);
    else
    {
        var _race = obj_game.xmas.race;
        xmas_event_step(_race, _menu, _pause, xmas_race_start, xmas_race_free);
        if (_race == obj_game.xmas.race) _race.step_song();
    }
}

/// Draws the race over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_race_draw() { if (!xmas_howto_draw(obj_game.xmas.race)) obj_game.xmas.race.draw(); }

/// A race. _first: player 1's snake (0 Peto, 1 Sockee); _seed: makes the slope, so the same number
/// is the same slope. (Against the computer the other snake is Ari.)
function HissRace(_first, _seed) : HissEvent() constructor
{
    seed = _seed;
    view_w = RACE_VIEW_W;       // how much of the slope a view is wide
    tags = false;               // whether the snakes' names are over them (online: YOU and FRIEND)
    tag_size = 0.3;             // ... and how big those are
    end_t = 0;                  // steps since both were down
    first_t = 0;                // steps since the first one was
    surf = [-1, -1];
    balls = [];                 // snowballs: { x, y, to, life, far }
    clods = [];                 // snow thrown with a tail: { x, y, vx, vy, life, to }
    storms = [];                // blizzards: { x, y, dir (1 down, -1 up), to, life, hit }
    bump_t = 0;
    broken = [];                // the snowmen that were run into
    riders = [];
    for (var _i = 0; _i < 2; _i++)
    {
        array_push(riders,
        {
            pid: _i, who: (_i == 0) ? _first : xmas_second_snake(_first),
            x: (_i == 0) ? -50 : 50, y: 0, z: 0,
            ang: 0,             // where the board points: 0 straight down, more is to the right
            v: 0, vz: 0, kick: 0,
            air: "",            // "" on the snow | "hop" | "ramp"
            trick_t: 0, tricks: 0,
            face: (_i == 0) ? 1 : -1,           // the way its head looks: 1 right, -1 left
            angs: array_create(14, 0),          // where the board pointed in the last steps (its body follows)
            crash_t: 0, safe_t: 0, boost_t: 0, slow_t: 0, face_t: 0, brake_t: 0, dig_t: 0, hit_t: 0, hit_dir: 0, icy: false, tuck: false,
            item: -1, item_t: 0,                // its present; steps since it got it, counting down
            time: -1,           // its time in steps, once it's down
            cam_x: 0, cam_y: 0, shake: 0,
            flap: 0,            // how much its hat streams behind it (0 to 1): while it's boosted, and on its lap
            party_t: 0,         // steps since it began to celebrate (or to roll out) after the finish
            lap: 0, lap_at: 0, lap_side: 1,     // how much of its victory lap it has done, in degrees; where on it it is; which way round
            cheer_t: 0, cheers: 0, wave: 0,     // steps it has cheered; how many jumps; how high its tail waves (0 to 1)
            trail: [], note: "", note_t: 0, note_col: c_white,
        });
    }

    // ---------- The slope ----------

    rows = array_create(RACE_LEN div RACE_ROW + 8);
    for (var _i = 0; _i < array_length(rows); _i++) rows[_i] = [];

    /// Puts a thing on the slope. two: what each snake did with it (a gate passed, a present taken); item: what's in a
    /// present (0 a snowball, 1 a gust of speed, 2 a blizzard); hit_t: when a tape was cut, at vx from its middle.
    static put = function(_kind, _x, _y, _size = 1)
    {
        var _o = { kind: _kind, x: _x, y: _y, size: _size, hit_t: 0, vx: 0, two: [0, 0], spr: -1, item: 0 };
        array_push(rows[clamp(_y div RACE_ROW, 0, array_length(rows) - 1)], _o);
        return _o;
    };

    /// The middle of the way that is always free, at _y.
    static way = function(_y) { return 80 * dsin(_y * 0.11 + seed) + 36 * dsin(_y * 0.29 + seed * 0.7); };

    /// A pine, a rock or a snowman somewhere at _y, off the free way.
    static scatter = function(_kind, _y, _room = 50)
    {
        repeat (8)
        {
            var _x = random_range(-RACE_SIDE + 8, RACE_SIDE - 8);
            if (abs(_x - way(_y)) < _room) continue;
            put(_kind, _x, _y, random_range(0.8, 1.05));
            return;
        }
    };

    /// One gate, a little off the free way.
    static gate = function(_y) { put("gate", clamp(way(_y) + choose(-1, 1) * random_range(30, 70), -118, 118), _y); };

    static build = function()
    {
        random_set_seed(seed);
        // The village and the forest on both banks, all the way.
        var _scene = [spr_xmas_pine, spr_xmas_tree, spr_xmas_pine, spr_xmas_lamp, spr_xmas_pine, spr_xmas_cane, spr_xmas_tree, spr_xmas_snowman, spr_xmas_pine, spr_xmas_gifts, spr_xmas_lamp];
        for (var _s = -1; _s <= 1; _s += 2)
        {
            var _k = irandom(10);
            for (var _y = 20 + (_s + 1) * 30; _y < RACE_LEN + 700; _y += random_range(80, 130))
            {
                var _o = put("edge", _s * random_range(222, 244), _y, _s);
                _o.spr = _scene[_k mod array_length(_scene)];
                _k += irandom_range(1, 3);
            }
        }
        var _kinds = ["forest", "logs", "ramps", "ice"];
        var _bag = [], _last = "", _n = 0;
        var _y = 650;
        gate(_y);
        _y += 200;
        while (_y < RACE_LEN - 1700)
        {
            // Each kind once, in a new order every time.
            if (array_length(_bag) == 0) _bag = array_shuffle(_kinds);
            var _k = array_pop(_bag);
            if (_k == _last) { array_insert(_bag, 0, _k); _k = array_pop(_bag); }
            _last = _k;
            _y = part(_k, _y);
            // One gate after each part, and a row of presents after every other one.
            gate(_y);
            _y += 170;
            if (_n mod 2 == 0)
            {
                // (One of each, in any order.)
                var _in = array_shuffle([0, 1, 2]);
                for (var _i = -1; _i <= 1; _i++) { var _o = put("gift", clamp(way(_y) + _i * 70, -156, 156), _y); _o.item = _in[_i + 1]; }
                _y += 170;
            }
            _n++;
        }
        // The last stretch: one more gate.
        if (_y < RACE_LEN - 500) gate((_y + RACE_LEN) / 2);
        for (var _i = 0; _i < array_length(rows); _i++) array_sort(rows[_i], function(_a, _b) { return sign(_a.y - _b.y); });
        randomise();
    };

    /// More trees and lamps further out, for a view as wide as the screen. (Only to look at.)
    static widen = function()
    {
        var _scene = [spr_xmas_pine, spr_xmas_tree, spr_xmas_pine, spr_xmas_lamp, spr_xmas_pine, spr_xmas_gifts, spr_xmas_pine, spr_xmas_snowman];
        for (var _s = -1; _s <= 1; _s += 2) for (var _y = 40; _y < RACE_LEN + 700; _y += random_range(34, 62))
        {
            var _o = put("edge", _s * random_range(290, 470), _y, _s);
            _o.spr = _scene[irandom(array_length(_scene) - 1)];
        }
        for (var _i = 0; _i < array_length(rows); _i++) array_sort(rows[_i], function(_a, _b) { return sign(_a.y - _b.y); });
    };

    /// A ramp, still being built: there's a tape before it.
    static ramp = function(_x, _y) { put("ramp", _x, _y); put("tape", _x, _y - RACE_TAPE_UP); };

    /// A row of three logs, without number _gap (-1: all of them).
    static logs = function(_y, _gap = -1)
    {
        for (var _k = 0; _k < 3; _k++) if (_k != _gap) put("log", (_k - 1) * RACE_LOG_STEP, _y + (_k mod 2) * 5, RACE_LOG);
    };

    /// Builds a part of the slope from _y down. Returns where it ends.
    static part = function(_kind, _y)
    {
        switch (_kind)
        {
            case "forest":
                repeat (19)
                {
                    scatter("pine", _y);
                    scatter(choose("pine", "pine", "rock", "snowman"), _y + 26, 56);
                    _y += 58;
                }
                return _y + 90;

            case "logs":
                // Some rows leave a wide gap; the others have to be jumped, or gone through between two logs.
                for (var _i = 0; _i < 5; _i++)
                {
                    var _gap = (_i mod 2 == 0) ? irandom(2) : -1;
                    logs(_y, _gap);
                    if (_gap >= 0) scatter("pine", _y + 120);
                    _y += 270;
                }
                return _y;

            case "ramps":
                repeat (2)
                {
                    var _w = way(_y), _side = (_w > 0) ? -1 : 1;
                    ramp(clamp(_w + _side * 84, -122, 122), _y);
                    if (abs(_w) < 36) ramp(clamp(_w - _side * 84, -122, 122), _y);
                    // Rocks to fly over.
                    for (var _k = 0; _k < 4; _k++) { scatter("rock", _y + 110 + _k * 55, 58); scatter("rock", _y + 130 + _k * 55, 58); }
                    _y += 600;
                }
                return _y;

            case "ice":
                for (var _i = 0; _i < 4; _i++)
                {
                    put("ice", clamp(way(_y) + random_range(-40, 40), -92, 92), _y, 1);
                    scatter("snowman", _y + 90, 60);
                    scatter(choose("rock", "pine"), _y + 130, 60);
                    _y += 230;
                }
                return _y;
        }
        return _y;
    };

    // ---------- Playing ----------

    static chime = function(_name) { xmas_sfx(_name); };

    /// A word over snake _p's half.
    static tell = function(_p, _text, _col = c_white, _time = 70) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    /// The keys of snake _p: what is held and pressed, and which set they are ("p1" or "p2").
    static controls = function(_p) { return read_controls(_p.pid, 2); };
    static key_set = function(_p) { return (_p.pid == 0) ? "p1" : "p2"; };

    static crash = function(_p, _time = 50, _text = "OUCH!")
    {
        _p.crash_t = _time;
        _p.v = 0;
        _p.kick = 0;
        _p.vz = 0;
        _p.z = 0;
        _p.air = "";
        _p.trick_t = 0;
        _p.boost_t = 0;
        _p.dig_t = 0;
        _p.hit_t = 0;
        _p.shake = 12;
        puff(_p.x, _p.y, 26, c_white, 3.6);
        sound("smash");
        sound("bonk");
        tell(_p, _text, make_colour_rgb(255, 130, 120));
    };

    static step = function()
    {
        t++;
        if (bump_t > 0) bump_t--;
        if (phase == "ready")
        {
            if (t == 30 || t == 80 || t == 130) sound("select");
            if (t == 180) { phase = "go"; t = 0; sound("flag"); for (var _i = 0; _i < 2; _i++) tell(riders[_i], "GO!", make_colour_rgb(160, 255, 140), 50); }
        }
        // (A snowman comes together again.)
        for (var _i = 0; _i < array_length(broken); _i++) if (broken[_i].hit_t > 0) broken[_i].hit_t--;
        for (var _i = 0; _i < 2; _i++) { move(riders[_i]); riders[_i].flap = approach(riders[_i].flap, (riders[_i].boost_t > 0 || on_lap(riders[_i])) ? 1 : 0, 0.12); }
        meet();
        move_balls();
        move_clods();
        move_storms();
        move_bits();

        if (phase != "go") return;
        var _a = riders[0], _b = riders[1];
        if (_a.time >= 0 || _b.time >= 0) first_t++;
        if (_a.time >= 0 && _b.time >= 0) end_t++;
        // (The winner does its lap and cheers before the results come.)
        if (_a.time >= 0 && _b.time >= 0) { if (end_t >= 110 && (max(_a.cheer_t, _b.cheer_t) >= RACE_CHEER || end_t >= 700)) finish(); }
        else if (first_t >= RACE_WAIT) finish();
    };

    /// One step while the results are shown: the winner goes on cheering behind them.
    static after = function()
    {
        t++;
        for (var _i = 0; _i < 2; _i++) if (riders[_i].time >= 0) { celebrate(riders[_i]); riders[_i].flap = approach(riders[_i].flap, on_lap(riders[_i]) ? 1 : 0, 0.12); }
        move_bits();
    };

    song = false;               // true once its tune has begun

    /// The music, every step: the race's tune begins at GO.
    static step_song = function()
    {
        if (song || paused || phase == "ready") return;
        song = true;
        xmas_games_music();
    };

    static award = function(_who) { xmas_games_won(_who); };
    static tally = function() { return undefined; };     // the score on the results, if it isn't Peto's and Sockee's cups

    /// The race is over: who won, and on to the results.
    static finish = function()
    {
        var _a = riders[0], _b = riders[1];
        phase = "over";
        balls = [];
        clods = [];
        storms = [];
        if (_a.time >= 0 && _b.time >= 0 && _a.time == _b.time) winner = 2;
        else winner = (_b.time < 0 || (_a.time >= 0 && _a.time < _b.time)) ? 0 : 1;
        if (winner < 2) award(riders[winner].who);
        sound("boss_win");
    };

    /// One step of snake _p.
    static move = function(_p)
    {
        var _in = controls(_p);
        var _playing = phase == "go" && _p.time < 0;
        if (_p.note_t > 0) _p.note_t--;
        if (_p.shake > 0) _p.shake--;
        if (_p.item_t > 0) _p.item_t--;
        if (_p.slow_t > 0) _p.slow_t--;
        if (_p.face_t > 0) _p.face_t--;
        if (_p.brake_t > 0) _p.brake_t--;
        if (_p.dig_t > 0 && --_p.dig_t == RACE_TAIL_IN) dive(_p);
        if (_p.hit_t > 0) _p.hit_t--;
        if (_p.safe_t > 0) _p.safe_t--;
        if (_p.time >= 0 && _p.y > RACE_LEN - 400) { celebrate(_p); return; }
        if (_p.crash_t > 0)
        {
            _p.crash_t--;
            if (_p.crash_t == 0) { _p.safe_t = 75; _p.v = 2; _p.ang = 0; }
            camera(_p);
            return;
        }

        // Turning, and the speed.
        var _turn = (_playing && _p.hit_t == 0) ? (_in.right - _in.left) : 0;
        _p.tuck = _playing && _in.down && _p.air == "";
        var _rate = 3.4;
        if (_p.air != "") _rate = 1.8; else if (_p.icy) _rate = 0.7; else if (_p.tuck) _rate = 1.7;
        if (_p.hit_t > 0) { _p.ang = approach(_p.ang, _p.hit_dir * 74, 9); _p.face = _p.hit_dir; }     // (hit: it's thrown round)
        else if (_turn != 0) _p.ang = clamp(_p.ang + _turn * _rate, -62, 62);
        else if (!_p.icy && _p.air == "") _p.ang = approach(_p.ang, 0, 1.3);
        var _aim = 0;
        if (_playing)
        {
            _aim = (_p.tuck ? RACE_TUCK : RACE_BASE);
            if (_p.icy) _aim += 0.8;
            if (_p.boost_t > 0) { _aim = RACE_BOOST; _p.boost_t--; }
            _aim *= 0.5 + 0.5 * dcos(_p.ang);
            if (abs(_p.x) > RACE_SIDE && _p.air == "") _aim *= 0.6;
            if (_p.slow_t > 0) _aim *= RACE_BLIZ_SLOW;
            if (_p.dig_t > 0 && _p.dig_t <= RACE_TAIL_IN) _aim = min(_aim, _p.v);       // (no faster while the tail is in the snow)
        }
        if (_p.air == "" || !_playing) _p.v = approach(_p.v, _aim, (_aim < _p.v) ? 0.09 : ((_p.boost_t > 0) ? 0.3 : 0.075));
        if (_turn != 0 && _p.air == "") _p.face = _turn;
        array_insert(_p.angs, 0, _p.ang);
        array_pop(_p.angs);
        _p.kick *= 0.9;
        var _from = _p.y;
        _p.x = clamp(_p.x + dsin(_p.ang) * _p.v + _p.kick, -RACE_EDGE, RACE_EDGE);
        _p.y += dcos(_p.ang) * _p.v;

        // Jumping, and tricks in the air off a ramp.
        if (_playing && _in.jump_pressed)
        {
            if (_p.air == "") { _p.air = "hop"; _p.vz = 3.7; _p.tricks = 0; sound("jump"); }
            else if (_p.air == "ramp" && _p.trick_t == 0) { _p.trick_t = RACE_TRICK; sound("whip"); }
        }
        if (_p.trick_t > 0 && --_p.trick_t == 0) { _p.tricks++; sound("gem"); }
        if (_p.air != "")
        {
            _p.z += _p.vz;
            _p.vz -= (_p.air == "ramp") ? 0.17 : 0.22;
            if (_p.z <= 0 && _p.vz < 0) land(_p);
        }
        if (_p.crash_t > 0) { camera(_p); return; }

        // Its tail, and its present.
        if (_playing && _in.parry && _p.brake_t == 0 && _p.air == "" && _p.hit_t == 0)
        {
            _p.brake_t = RACE_BRAKE_WAIT;
            _p.dig_t = RACE_TAIL_UP + RACE_TAIL_IN;
            sound("whip");
        }
        if (_playing && _in.tongue && _p.item >= 0 && _p.item_t < 24) use(_p);

        touch(_p, _from);

        wake(_p);

        // The finish.
        if (_playing && _p.y >= RACE_LEN)
        {
            _p.time = t;
            _p.boost_t = 0;
            _p.slow_t = 0;
            _p.face_t = 0;
            var _first = riders[1 - _p.pid].time < 0;
            tell(_p, _first ? "FIRST!" : "FINISHED!", make_colour_rgb(255, 230, 120), 160);
            sound(_first ? "oneup" : "right");
            for (var _i = -2; _i <= 2; _i++) puff(_i * 60, RACE_LEN, 14, make_colour_hsv(irandom(255), 170, 255), 4);
        }
        camera(_p);
    };

    // ---------- After the finish ----------

    /// Whether snake _p has won, as far as is known by now. (Side by side: both have.)
    static has_won = function(_p) { var _o = riders[1 - _p.pid]; return _p.time >= 0 && (_o.time < 0 || _p.time <= _o.time); };
    static on_lap = function(_p) { return _p.party_t > 0 && _p.cheer_t == 0 && has_won(_p); };

    /// Whether snake _p's cheering is heard. (On one PC always.)
    static heard_near = function(_p) { return phase == "go"; };

    /// One step of snake _p after the finish. The winner does a victory lap, a ring in the snow under the banner, then
    /// it stops in the middle of it and cheers for as long as it's on the screen. The other one rolls out beside it.
    static celebrate = function(_p)
    {
        if (++_p.party_t == 1)
        {
            static _none = ["crash_t", "safe_t", "boost_t", "slow_t", "face_t", "dig_t", "hit_t", "trick_t", "kick"];
            for (var _i = 0; _i < array_length(_none); _i++) _p[$ _none[_i]] = 0;
            _p.icy = false;
            _p.tuck = false;
            if (_p.air != "") _p.air = "hop";
            _p.lap_side = (_p.x < 0) ? -1 : 1;
        }
        var _cy = RACE_LEN + RACE_PARTY, _won = has_won(_p), _tie = riders[0].time == riders[1].time;
        var _to_x = 0, _to_y = _cy, _aim = 4.6;
        if (_won && _p.lap < 350)
        {
            // Round and round goes the ring: it steers for a point on it a little ahead of itself.
            var _at = darctan2(_p.lap_side * _p.x / 118, (_cy - _p.y) / 78);
            if (_p.party_t > 1) _p.lap += angle_difference(_at, _p.lap_at);
            _p.lap_at = _at;
            _to_x = _p.lap_side * 118 * dsin(_at + 40);
            _to_y = _cy - 78 * dcos(_at + 40);
            if (_p.party_t mod 3 == 0) puff(_p.x - dsin(_p.ang) * 50, _p.y - dcos(_p.ang) * 50, 2, make_colour_hsv(irandom(255), 170, 255), 2);
        }
        else
        {
            if (_won) _to_x = _tie ? _p.pid * 90 - 45 : 0; else { _to_x = _p.lap_side * 140; _to_y += 50; }
            var _far = point_distance(_p.x, _p.y, _to_x, _to_y);
            _aim = min(4.6, _far * 0.07);
            if (_far < 8 || (!_won && _p.y > _to_y)) _aim = 0;
        }
        _p.v = approach(_p.v, _aim, 0.14);
        if (_aim > 0)
        {
            var _turn = clamp(angle_difference(darctan2(_to_x - _p.x, _to_y - _p.y), _p.ang), -6, 6);
            _p.ang += _turn;
            if (abs(_turn) > 1) _p.face = sign(_turn);
        }
        else
        {
            _p.ang += clamp(angle_difference(0, _p.ang), -5, 5);
            if (!_won) _p.face = -_p.lap_side;          // (it looks at the winner)
            else if (_p.v < 0.5) cheer(_p);
        }
        array_insert(_p.angs, 0, _p.ang);
        array_pop(_p.angs);
        _p.x = clamp(_p.x + dsin(_p.ang) * _p.v, -RACE_EDGE, RACE_EDGE);
        _p.y += dcos(_p.ang) * _p.v;
        if (_p.trick_t > 0) _p.trick_t--;
        if (_p.air != "")
        {
            _p.z += _p.vz;
            _p.vz -= 0.2;
            if (_p.z <= 0 && _p.vz < 0) { _p.z = 0; _p.vz = 0; _p.air = ""; puff(_p.x, _p.y, 7); }
        }
        wake(_p);
        camera(_p);
    };

    /// One step of the winner's cheering: a jump to one side, one to the other, its tail waving, then a big jump with a
    /// trick, and so on; and fireworks over it.
    static cheer = function(_p)
    {
        var _n = _p.cheer_t++ mod 180;
        if (_p.cheer_t == 1) { tell(_p, "HURRAY!", make_colour_rgb(255, 230, 120), 100); if (heard_near(_p)) sound("oneup"); }
        if (_n == 0 || _n == 34 || _n == 124)
        {
            _p.air = "hop";
            _p.vz = (_n == 124) ? 4.4 : 3;
            _p.face = -_p.face;
            if (_n == 124) _p.trick_t = RACE_TRICK;
            if (++_p.cheers <= 3 && heard_near(_p)) sound((_n == 124) ? "whip" : "jump");
        }
        _p.wave = (_n >= 68 && _n < 122) ? abs(dsin((_n - 68) / 54 * 540)) : 0;
        if (_p.cheer_t mod 28 != 1) return;
        var _x = random_range(-165, 165), _y = RACE_LEN + RACE_PARTY + random_range(-110, -20);
        puff(_x, _y, 26, make_colour_hsv(irandom(255), 170, 255), 4.4);
        puff(_x, _y, 8, c_white, 2);
    };

    /// Its tracks, and the snow it throws up in a turn.
    static wake = function(_p)
    {
        if (t mod 3 == 0 && _p.v > 0.5)
        {
            array_push(_p.trail, { x: _p.x, y: _p.y, on: _p.air == "" });
            if (array_length(_p.trail) > 60) array_delete(_p.trail, 0, 1);
        }
        if (_p.air == "" && abs(_p.ang) > 30 && _p.v > 2 && t mod 2 == 0) puff(_p.x - sign(_p.ang) * 8, _p.y, 1, c_white, 1.6);
        if (_p.boost_t > 0 && t mod 2 == 0) puff(_p.x, _p.y - 8, 1, make_colour_rgb(255, 220, 60), 1.6);
    };

    static camera = function(_p)
    {
        // (After the finish it stands still, over the whole ring of the victory lap.)
        if (_p.party_t > 0)
        {
            _p.cam_x = lerp(_p.cam_x, 0, 0.05);
            _p.cam_y = lerp(_p.cam_y, RACE_LEN - 175, 0.05);
            return;
        }
        _p.cam_x = lerp(_p.cam_x, clamp(_p.x * 0.6, -76, 76), 0.12);
        _p.cam_y = _p.y - RACE_HORIZON - RACE_BACK - _p.z * 0.35;        // (high in the air, the view rises a little)
    };

    /// Down on the snow again.
    static land = function(_p)
    {
        var _ramp = _p.air == "ramp";
        _p.z = 0;
        _p.vz = 0;
        _p.air = "";
        puff(_p.x, _p.y, _ramp ? 14 : 6);
        if (!_ramp) return;
        // In the middle of a trick: that hurts. (Nearly done is done.)
        if (_p.trick_t > 5) { crash(_p, 50, "TOO LATE!"); return; }
        if (_p.trick_t > 0) { _p.trick_t = 0; _p.tricks++; }
        if (_p.tricks == 0) { _p.boost_t = max(_p.boost_t, 12); return; }
        _p.boost_t = max(_p.boost_t, 20 + 30 * _p.tricks);
        tell(_p, (_p.tricks == 1) ? "TRICK!" : ((_p.tricks == 2) ? "DOUBLE TRICK!" : "TRIPLE TRICK!"), make_colour_rgb(255, 230, 120));
        sound("right");
    };

    /// What snake _p touches on the slope, on its way from _from to its y.
    static touch = function(_p, _from)
    {
        _p.icy = false;
        if (_p.time >= 0) return;
        for (var _i = max(0, (_from - 60) div RACE_ROW); _i <= min(array_length(rows) - 1, (_p.y + 60) div RACE_ROW); _i++)
        {
            var _row = rows[_i];
            for (var _k = 0; _k < array_length(_row); _k++)
            {
                var _o = _row[_k];
                if (_o.kind == "edge") continue;
                var _dx = abs(_p.x - _o.x), _dy = abs(_p.y - _o.y);
                var _cross = _from < _o.y && _p.y >= _o.y;
                switch (_o.kind)
                {
                    case "pine":
                        if (_dx < 15 && _dy < 9 && _p.z < 60 && _p.safe_t == 0) { crash(_p); return; }
                        break;
                    case "rock":
                        if (_dx < 23 * _o.size && _dy < 9 && _p.z < 14 && _p.safe_t == 0) { crash(_p); return; }
                        break;
                    case "log":
                        if (_cross && _dx < 56 * _o.size && _p.z < 8 && _p.safe_t == 0) { crash(_p, 44, "JUMP!"); return; }
                        break;
                    case "snowman":
                        // It goes to pieces, and comes together again later.
                        if (_o.hit_t == 0 && _dx < 21 && _dy < 11 && _p.z < 38 && _p.safe_t == 0)
                        {
                            break_man(_o);
                            _p.v *= 0.4;
                            _p.boost_t = 0;
                            _p.shake = 6;
                            sound("smash");
                            tell(_p, "SORRY, SNOWMAN!");
                        }
                        break;
                    case "ice":
                        if (_p.air == "" && sqr(_dx / (80 * _o.size)) + sqr(_dy / (42 * _o.size)) < 1) _p.icy = true;
                        break;
                    case "ramp":
                        if (_cross && _dx < 48 && _p.air == "")
                        {
                            _p.air = "ramp";
                            _p.vz = 4.6 + _p.v * 0.2;
                            _p.tricks = 0;
                            _p.trick_t = 0;
                            _p.z = 4;
                            sound("spring");
                        }
                        break;
                    case "tape":
                        if (_cross && _o.hit_t == 0 && _dx < RACE_TAPE && _p.z < 22) { cut_tape(_o, round(_p.x - _o.x)); chime("snip"); }
                        break;
                    case "gate":
                        if (!_cross || _dx >= 46) break;
                        _o.two[_p.pid] = 1;
                        _p.boost_t = max(_p.boost_t, RACE_GATE);
                        tell(_p, "GATE!", make_colour_rgb(160, 255, 140), 40);
                        sound("flag");
                        break;
                    case "gift":
                        if (_o.two[_p.pid] == 0 && _dx < 24 && _dy < 16 && _p.z < 30)
                        {
                            _o.two[_p.pid] = 1;
                            puff(_o.x, _o.y - 10, 12, [make_colour_rgb(255, 120, 130), make_colour_rgb(255, 220, 110), make_colour_rgb(120, 165, 255)][_o.item]);
                            // (A new one takes the old one's place. Each has a sound of its own.)
                            _p.item = _o.item;
                            _p.item_t = 40;
                            chime(["got_ball", "got_gust", "got_storm"][_p.item]);
                        }
                        break;
                }
            }
        }
    };

    static break_man = function(_o)
    {
        _o.hit_t = 500;
        if (!array_contains(broken, _o)) array_push(broken, _o);
        puff(_o.x, _o.y - 16, 30, c_white, 3.4);
    };

    /// A tape is cut, _at pixels from its middle. (It stays cut, for both snakes.)
    static cut_tape = function(_o, _at)
    {
        _o.hit_t = max(1, t);
        _o.vx = _at;
        for (var _i = 0; _i < 10; _i++) puff(_o.x + _at, _o.y - 20, 1, (_i mod 2 == 0) ? make_colour_rgb(255, 194, 26) : make_colour_rgb(42, 26, 48), 2.4);
    };

    static use = function(_p)
    {
        var _to = riders[1 - _p.pid];
        var _what = _p.item;
        _p.item = -1;
        if (_what == 1) { _p.boost_t = 100; sound("charge"); tell(_p, "WHOOSH!", make_colour_rgb(255, 230, 120), 50); }
        else if (_to.time >= 0) sound("rebound");      // (the other one is down already)
        else if (_what == 0)
        {
            // (Too far away, it melts on the way.)
            throw_ball(_p, point_distance(_p.x, _p.y, _to.x, _to.y) > RACE_BALL_FAR);
        }
        else
        {
            send_storm(_p, (_to.y >= _p.y) ? 1 : -1);
            tell(_p, "BLIZZARD!", make_colour_rgb(190, 230, 255), 50);
        }
    };

    static throw_ball = function(_p, _far)
    {
        array_push(balls, { x: _p.x, y: _p.y, to: 1 - _p.pid, life: _far ? 45 : 320, far: _far });
        sound("throw_");
    };

    static send_storm = function(_p, _dir)
    {
        array_push(storms, { x: _p.x, y: _p.y, dir: _dir, to: 1 - _p.pid, life: 600, hit: false });
        chime("storm");
    };

    /// Snake _p's tail, swung up, comes down into the snow: it brakes, and the snow flies back up the
    /// slope. (In the air by now, there's no snow: it can try again.)
    static dive = function(_p)
    {
        if (_p.air != "") { _p.dig_t = 0; _p.brake_t = 0; return; }
        _p.v *= RACE_BRAKE;
        throw_snow(_p);
    };

    /// The snow that snake _p's tail throws back.
    static throw_snow = function(_p)
    {
        var _x = _p.x - dsin(_p.ang) * 58, _y = _p.y - dcos(_p.ang) * 58;
        for (var _i = -4; _i <= 4; _i++)
        {
            var _a = _p.ang + _i * 6, _f = random_range(6, 8.5);
            array_push(clods, { x: _x, y: _y, vx: -dsin(_a) * _f, vy: -dcos(_a) * _f, life: irandom_range(20, 26), to: 1 - _p.pid });
        }
        puff(_x, _y, 9, c_white, 1.8);
        chime("scrape");
    };

    /// The thrown snow. In the other snake's face, it covers its view for a moment.
    static move_clods = function()
    {
        for (var _i = array_length(clods) - 1; _i >= 0; _i--)
        {
            var _c = clods[_i], _p = riders[_c.to];
            _c.x += _c.vx;
            _c.y += _c.vy;
            if (_p.time < 0 && _p.crash_t == 0 && _p.z < 30 && point_distance(_c.x, _c.y, _p.x, _p.y) < 22)
            {
                if (_p.face_t < RACE_FACE) blind(_p);
                puff(_c.x, _c.y, 8);
                _c.life = 0;
            }
            if (--_c.life <= 0) array_delete(clods, _i, 1);
        }
    };

    /// Snow in snake _p's face.
    static blind = function(_p)
    {
        _p.face_t = RACE_FACE + 14;         // (the last steps it slides off)
        sound("splash");
        sound("squelch");
        tell(riders[1 - _p.pid], "BULLSEYE!", make_colour_rgb(160, 255, 140), 60);
    };

    /// The blizzards: straight on, whatever the other snake does. It can steer out of the way.
    static move_storms = function()
    {
        for (var _i = array_length(storms) - 1; _i >= 0; _i--)
        {
            var _b = storms[_i], _p = riders[_b.to];
            _b.y += _b.dir * ((_b.dir > 0) ? 12 : 8);
            if (!_b.hit && _p.time < 0 && _p.crash_t == 0 && _p.safe_t == 0 && abs(_p.x - _b.x) < RACE_BLIZ_W / 2 + 6 && abs(_p.y - _b.y) < 55)
            {
                _b.hit = true;
                freeze(_p);
            }
            // (Once well past the other snake, it's over.)
            if ((_b.y - _p.y) * _b.dir > 300) _b.life = min(_b.life, 20);
            if (--_b.life <= 0) array_delete(storms, _i, 1);
        }
    };

    /// A blizzard has caught snake _p.
    static freeze = function(_p)
    {
        _p.v *= RACE_BLIZ_SLOW;
        _p.slow_t = RACE_BLIZ_TIME;
        _p.shake = 8;
        sound("hiss");
        tell(_p, "BRRR!", make_colour_rgb(190, 230, 255));
    };

    /// Where snake _p's head and the pieces of its body are, as drawn: [x, y] each.
    static body = function(_p)
    {
        var _x = _p.x, _y = _p.y, _all = [[_x, _y]];
        for (var _k = 1; _k <= 6; _k++)
        {
            var _a = _p.angs[min(_k * 2, array_length(_p.angs) - 1)];
            _x -= dsin(_a) * 9;
            _y -= dcos(_a) * 9;
            array_push(_all, [_x, _y]);
        }
        return _all;
    };

    /// The two snakes touch, with their heads or anywhere along their bodies. The one that steers into
    /// the other (or runs into it from behind) is the hitter: nothing happens to it. The other one is
    /// thrown into a sharp turn, without control for a moment: hit at the front, away from the hitter;
    /// hit at the back, its tail goes that way, and so its nose the other. Nobody's speed changes by
    /// the touch itself: the turn is what slows it down.
    static meet = function()
    {
        var _a = riders[0], _b = riders[1];
        if (phase != "go" || bump_t > 0 || _a.time >= 0 || _b.time >= 0 || _a.crash_t > 0 || _b.crash_t > 0 || abs(_a.z - _b.z) > 20) return;
        if (abs(_a.y - _b.y) > 90 || abs(_a.x - _b.x) > 130) return;
        var _pa = body(_a), _pb = body(_b), _near = 25, _side = 0, _ia = 0, _ib = 0;
        for (var _i = 0; _i < 7; _i++) for (var _k = 0; _k < 7; _k++)
        {
            var _d = point_distance(_pa[_i][0], _pa[_i][1], _pb[_k][0], _pb[_k][1]);
            if (_d < _near) { _near = _d; _side = _pb[_k][0] - _pa[_i][0]; _ia = _i; _ib = _k; }
        }
        if (_near >= 25) return;
        if (abs(_side) < 1) _side = _b.x - _a.x;
        var _s = (_side < 0) ? -1 : 1;          // the side snake _b is on
        // How fast each one goes sideways into the other.
        var _fa = _s * dsin(_a.ang) * _a.v, _fb = -_s * dsin(_b.ang) * _b.v;
        var _who = -1;
        if (abs(_fa - _fb) > 0.4) _who = (_fa > _fb) ? 0 : 1;
        else if (_ia != _ib) _who = (_ia < _ib) ? 0 : 1;
        var _x = (_pa[_ia][0] + _pb[_ib][0]) / 2, _y = (_pa[_ia][1] + _pb[_ib][1]) / 2;
        if (_who < 0) { bounce(_s, _x, _y); return; }
        var _at = (_who == 0) ? _ib : _ia, _away = (_who == 0) ? _s : -_s;
        knock(_who, _away, (_at < 3) ? _away : -_away, 25 - _near, _x, _y);
    };

    /// Just as hard from both sides: they only bounce apart. (Snake 1 is on side _s; they touch at _x, _y.)
    static bounce = function(_s, _x, _y)
    {
        riders[0].kick = -_s * 3;
        riders[1].kick = _s * 3;
        bump_t = 16;
        sound("bonk");
        puff(_x, _y, 14);
    };

    /// Snake _who hits the other one: it goes _push pixels to side _away, and is thrown round to side _dir.
    static knock = function(_who, _away, _dir, _push, _x, _y)
    {
        var _hit = riders[1 - _who];
        _hit.x += _away * _push;
        _hit.kick = _away * 3;
        _hit.hit_t = RACE_HIT;
        _hit.hit_dir = _dir;
        _hit.shake = max(_hit.shake, 10);
        bump_t = RACE_HIT + 25;
        sound("bonk");
        puff(_x, _y, 14);
        tell(_hit, "WHOA!", make_colour_rgb(255, 170, 120), 45);
        tell(riders[_who], "GOTCHA!", make_colour_rgb(160, 255, 140), 45);
        sound("whip");
    };

    static move_balls = function()
    {
        for (var _i = array_length(balls) - 1; _i >= 0; _i--)
        {
            var _b = balls[_i], _p = riders[_b.to];
            var _d = point_distance(_b.x, _b.y, _p.x, _p.y);
            var _go = max(9, _p.v + 4), _gone = false;
            if (_d <= _go + 6)
            {
                _gone = true;
                if (_p.z > 14) tell(_p, "DODGED!", make_colour_rgb(160, 255, 140));
                else if (_p.crash_t == 0 && _p.safe_t == 0 && _p.time < 0) crash(_p, 40, "SPLAT!");
                puff(_b.x, _b.y, 16);
            }
            else
            {
                var _dir = point_direction(_b.x, _b.y, _p.x, _p.y);
                _b.x += lengthdir_x(_go, _dir);
                _b.y += lengthdir_y(_go, _dir);
                if (t mod 2 == 0) puff(_b.x, _b.y - 14, 1, c_white, 0.8);
            }
            if (!_gone && _b.life <= 1 && _b.far) { puff(_b.x, _b.y, 12); tell(riders[1 - _b.to], "TOO FAR!", make_colour_rgb(255, 170, 120)); }
            if (_gone || --_b.life <= 0 || _p.time >= 0) array_delete(balls, _i, 1);
        }
    };

    // ---------- Drawing: with the game's own snakes, ground, scenery and night sky ----------

    static draw = function()
    {
        for (var _i = 0; _i < 2; _i++) draw_view(_i, _i * 320);
        if (phase == "over") { draw_over(); return; }
        if (!paused) for (var _i = 0; _i < 2; _i++) draw_hud(riders[_i], _i * 320);
        draw_middle();
        if (paused) draw_paused();
    };

    /// Snake _i's view, from _x on: on a surface of its own, twice the size of the HUD's units, so it's
    /// sharp at 1280 x 720.
    static draw_view = function(_i, _x)
    {
        var _s = 640 / RACE_VIEW_W;
        if (!surface_exists(surf[_i])) surf[_i] = surface_create(view_w * _s, 720);
        var _m = matrix_get(matrix_world);
        surface_set_target(surf[_i]);
        matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, _s, _s, 1));
        draw_slope(riders[_i]);
        surface_reset_target();
        matrix_set(matrix_world, _m);
        // (Without blending: what is see-through in it was blended with the snow already.)
        gpu_set_blendenable(false);
        draw_surface_ext(surf[_i], _x, 0, 0.5, 0.5, 0, c_white, 1);
        gpu_set_blendenable(true);
    };

    /// The slope as snake _p sees it, coming down from the mountains at the top of the view.
    static draw_slope = function(_p)
    {
        var _cx = _p.cam_x - view_w / 2 + ((_p.shake > 0) ? irandom_range(-3, 3) : 0);
        var _cy = _p.cam_y + ((_p.shake > 0) ? irandom_range(-3, 3) : 0);
        var _bottom = _cy + RACE_VIEW_H, _w = view_w, _hor = RACE_HORIZON;
        draw_sky(_p, _cx);

        // The snow in the moonlight, lighter further down.
        var _far = make_colour_rgb(150, 178, 230), _near = make_colour_rgb(188, 212, 246);
        draw_rectangle_colour(0, _hor, _w, _hor + 150, _far, _far, _near, _near, false);
        draw_set_colour(_near);
        draw_rectangle(0, _hor + 150, _w, RACE_VIEW_H, false);
        draw_set_colour(c_white);
        // Little waves of snow: they show how fast it goes.
        for (var _y = floor(_cy / 44) * 44; _y < _bottom + 44; _y += 44)
        {
            var _n = abs(_y / 44);
            for (var _k = 0; _k < 2; _k++)
            {
                var _x = ((_n * 7919 + _k * 5233) mod (RACE_SIDE * 2)) - RACE_SIDE;
                draw_sprite_ext(spr_xmas_drift, (_n + _k) mod 3, _x - _cx, _y + _k * 19 - _cy, 1, 1, 0, c_white, 0.75 * haze(_y + _k * 19 - _cy));
            }
        }
        draw_banner(0, "START", _cx, _cy, true);
        draw_banner(RACE_LEN, "FINISH", _cx, _cy, true);

        // What lies flat: the ice, then the snakes' tracks.
        var _r1 = clamp((_cy - 80) div RACE_ROW, 0, array_length(rows) - 1), _r2 = clamp((_bottom + 130) div RACE_ROW, 0, array_length(rows) - 1);
        for (var _i = _r1; _i <= _r2; _i++)
        {
            var _row = rows[_i];
            for (var _k = 0; _k < array_length(_row); _k++)
            {
                var _o = _row[_k];
                if (_o.kind == "ice") draw_sprite_ext(spr_xmas_icepatch, 0, _o.x - _cx, _o.y - _cy, _o.size, _o.size, 0, c_white, haze(_o.y - 30 - _cy));
            }
        }
        for (var _i = 0; _i < 2; _i++)
        {
            var _tr = riders[_i].trail;
            for (var _k = 1; _k < array_length(_tr); _k++)
            {
                var _a = _tr[_k - 1], _b = _tr[_k];
                if (!_a.on || !_b.on || _a.y - _cy < _hor || _a.y > _bottom + 20) continue;
                draw_set_alpha(haze(_a.y - _cy));
                draw_set_colour(make_colour_rgb(143, 172, 224));
                draw_line_width(_a.x - _cx, _a.y - _cy, _b.x - _cx, _b.y - _cy, 13);
                draw_set_colour(make_colour_rgb(160, 188, 236));
                draw_line_width(_a.x - _cx, _a.y - _cy, _b.x - _cx, _b.y - _cy, 8);
            }
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
        draw_bank(-1, _cx, _cy);
        draw_bank(1, _cx, _cy);
        // (The far end of it all melts into the mist at the mountains' foot.)
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_colour(0, _hor, _far, 1);
        draw_vertex_colour(_w, _hor, _far, 1);
        draw_vertex_colour(0, _hor + 30, _far, 0);
        draw_vertex_colour(_w, _hor + 30, _far, 0);
        draw_primitive_end();

        // What stands up, and the snakes among it, from the top of the view down.
        var _done = [false, false];
        for (var _i = _r1; _i <= _r2; _i++)
        {
            var _row = rows[_i];
            for (var _k = 0; _k < array_length(_row); _k++)
            {
                var _o = _row[_k];
                // (On its way up a ramp a snake is on it, not behind it.)
                var _oy = _o.y - ((_o.kind == "ramp") ? 46 : 0);
                for (var _s = 0; _s < 2; _s++) if (!_done[_s] && riders[_s].air == "" && riders[_s].y < _oy) { draw_rider(riders[_s], _cx, _cy); _done[_s] = true; }
                if (_o.y > _cy + _hor && _o.y < _bottom + 120) draw_thing(_o, _p, _cx, _cy);
            }
        }
        // (A snake in the air is over everything.)
        for (var _s = 0; _s < 2; _s++) if (!_done[_s]) draw_rider(riders[_s], _cx, _cy);

        draw_banner(0, "START", _cx, _cy, false);
        draw_banner(RACE_LEN, "FINISH", _cx, _cy, false);
        for (var _i = 0; _i < array_length(balls); _i++)
        {
            var _b = balls[_i];
            if (_b.y - _cy < _hor) continue;
            draw_shadow(_b.x - _cx, _b.y - _cy, 9);
            draw_sprite_ext(spr_xmas_snowball, 0, _b.x - _cx, _b.y - 14 - _cy, 1, 1, t * 12, c_white, 1);
        }
        for (var _i = 0; _i < array_length(clods); _i++)
        {
            var _c = clods[_i];
            if (_c.y - _cy > _hor) draw_sprite_ext(spr_xmas_snowball, 0, _c.x - _cx, _c.y - 6 - _cy, 0.45, 0.45, t * 15 + _i * 40, c_white, haze(_c.y - _cy));
        }
        for (var _i = 0; _i < array_length(storms); _i++) draw_storm(storms[_i], _cx, _cy);
        for (var _i = 0; _i < array_length(bits); _i++)
        {
            var _b = bits[_i];
            draw_set_colour(_b.col);
            draw_set_alpha(min(1, _b.life / _b.full * 1.6));
            draw_circle(_b.x - _cx, _b.y - _cy, _b.size, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);

        // The night, darker at the foot of the view; then the falling snow, as in Winter Wonderland.
        var _night = make_colour_rgb(44, 50, 128);
        draw_set_alpha(1);
        draw_primitive_begin(pr_trianglestrip);
        draw_vertex_colour(0, RACE_VIEW_H - 170, _night, 0);
        draw_vertex_colour(_w, RACE_VIEW_H - 170, _night, 0);
        draw_vertex_colour(0, RACE_VIEW_H, _night, 0.5);
        draw_vertex_colour(_w, RACE_VIEW_H, _night, 0.5);
        draw_primitive_end();
        for (var _i = 0; _i < 44 * _w / RACE_VIEW_W; _i++)
        {
            var _z = 0.35 + (_i mod 10) * 0.075;
            var _x = _i * 137.5 + sin(t * 0.015 + _i) * 22 - _cx * _z, _y = _i * 71.3 + t * (0.7 + _z) - _cy * _z * 0.5;
            _x = ((_x mod (_w + 20)) + _w + 20) mod (_w + 20) - 10;
            _y = ((_y mod 470) + 470) mod 470 - 10;
            draw_sprite_ext(spr_xmas_flake, 0, _x, _y, _z * 0.75, _z * 0.75, t * 0.8 + _i * 40, c_white, 0.35 + _z * 0.5);
        }

        // Streaks while it's boosted; the other snake's snow in its face.
        if (_p.boost_t > 0)
        {
            draw_set_alpha(0.6);
            for (var _i = 0; _i < 14 * _w / RACE_VIEW_W; _i++)
            {
                var _x = (_i * 97 + (t div 4) * 53) mod _w, _y = RACE_VIEW_H - ((_i * 131 + t * 26) mod (RACE_VIEW_H - _hor));
                draw_line_width(_x, _y, _x, _y + 50, 2);
            }
            draw_set_alpha(1);
        }
        if (_p.face_t > 0) draw_face(_p);
    };

    /// A blizzard: snow whirling round in a white cloud, as wide as what it hits.
    static draw_storm = function(_b, _cx, _cy)
    {
        var _x = _b.x - _cx, _y = _b.y - _cy, _w = RACE_BLIZ_W / 2;
        if (_y < RACE_HORIZON - 60 || _y > RACE_VIEW_H + 80) return;
        var _on = min(1, _b.life / 20, (600 - _b.life) / 8);
        for (var _i = 0; _i < 12; _i++)
        {
            var _px = _x + ((_i mod 4) - 1.5) * _w * 0.46 + sin(t * 0.11 + _i * 2.1) * 5, _py = _y + ((_i div 4) - 1) * 34 + cos(t * 0.13 + _i) * 5;
            draw_set_alpha(0.5 * _on * haze(_py));
            draw_set_colour((_i mod 2 == 0) ? make_colour_rgb(214, 232, 255) : c_white);
            draw_circle(_px, _py, _w * 0.32, false);
        }
        // The wind goes round and round.
        for (var _i = 0; _i < 13; _i++)
        {
            var _q = t * 9 + _i * 77, _py = _y - 54 + _i * 9, _h = haze(_py) * _on;
            for (var _k = 0; _k < 11; _k++)
            {
                var _x1 = _x + dcos(_q + _k * 11) * _w, _x2 = _x + dcos(_q + _k * 11 + 11) * _w;
                draw_set_alpha(_h * min(1, 0.25 + _k * 0.08));
                draw_set_colour((_i mod 3 == 0) ? make_colour_rgb(96, 146, 226) : c_white);
                draw_line_width(_x1, _py + dsin(_q + _k * 11) * 7, _x2, _py + dsin(_q + _k * 11 + 11) * 7, 3);
            }
        }
        for (var _i = 0; _i < 22; _i++)
        {
            var _py = _y - 54 + ((_i * 41 + t * 3) mod 108);
            draw_sprite_ext(spr_xmas_flake, 0, _x + dcos(t * 7 + _i * 53) * _w, _py, 0.9, 0.9, t * 6 + _i * 30, c_white, haze(_py) * _on);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// Snow in snake _p's face: most of its view is gone for a moment, then it slides off.
    static draw_face = function(_p)
    {
        var _q = clamp(_p.face_t / 14, 0, 1), _down = (1 - _q) * 70;
        static _spots = [[200, 235, 118], [105, 180, 80], [300, 175, 84], [95, 300, 82], [310, 310, 86], [200, 365, 82], [200, 130, 74], [50, 235, 52], [352, 245, 50], [130, 400, 40], [285, 405, 38], [45, 145, 24], [362, 130, 22], [30, 345, 22], [375, 365, 20]];
        for (var _l = 0; _l < 3; _l++)
        {
            draw_set_colour([make_colour_rgb(120, 160, 222), make_colour_rgb(222, 236, 253), c_white][_l]);
            draw_set_alpha(_q);
            // (A wide view has the spots more than once, the snake in the middle of them.)
            for (var _ox = (RACE_VIEW_W - view_w) / 2; _ox < view_w; _ox += RACE_VIEW_W) for (var _i = 0; _i < array_length(_spots); _i++)
            {
                var _s = _spots[_i];
                draw_circle(_ox + _s[0] - ((_l == 2) ? _s[2] * 0.16 : 0), _s[1] + _down - ((_l == 2) ? _s[2] * 0.18 : 0), max(2, _s[2] * [1.05, 1, 0.72][_l]), false);
            }
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// How much of something shows this far down the view: it melts into the mountains' foot.
    static haze = function(_y) { return clamp((_y - RACE_HORIZON) / 34, 0, 1); };

    /// Winter Wonderland's night sky and mountains (see obj_xmas_back), behind the top of the slope.
    static draw_sky = function(_p, _cx)
    {
        var _w = view_w, _h = RACE_HORIZON;
        var _c1 = make_colour_rgb(17, 22, 66), _c2 = make_colour_rgb(68, 88, 180);
        draw_rectangle_colour(0, 0, _w, _h + 4, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 26 * _w / RACE_VIEW_W; _i++)
        {
            draw_set_alpha(0.35 + 0.45 * abs(sin(t * 0.02 + _i * 1.7)));
            draw_set_colour((_i mod 5 == 0) ? make_colour_rgb(255, 230, 170) : c_white);
            draw_circle((_i * 97.3) mod _w, (_i * 33.7) mod _h, (_i mod 7 == 0) ? 1.6 : 0.8, false);
        }
        gpu_set_blendmode(bm_add);
        for (var _k = 0; _k < 3; _k++)
        {
            var _col = [make_colour_rgb(40, 230, 150), make_colour_rgb(70, 140, 255), make_colour_rgb(200, 80, 230)][_k];
            draw_primitive_begin(pr_trianglestrip);
            for (var _i = 0; _i <= 20; _i++)
            {
                var _q = _i / 20, _v = _q * 7 + _k * 2;
                var _y = 14 + _k * 7 + sin(_v + t * 0.012) * 5 + sin(_v * 2.3 - t * 0.017) * 3;
                draw_vertex_colour(_q * _w, _y - 20, _col, 0);
                draw_vertex_colour(_q * _w, _y + 6, _col, 0.2 + 0.12 * sin(_v * 1.7 + t * 0.02));
            }
            draw_primitive_end();
        }
        gpu_set_blendmode(bm_normal);
        // (Each half's moon is clear of its HUD.)
        var _mx = 236 - _cx * 0.04, _my = 15, _moon = make_colour_rgb(255, 250, 210);
        draw_set_colour(_moon);
        draw_set_alpha(0.12);
        draw_circle(_mx, _my, 19, false);
        draw_set_alpha(1);
        draw_circle(_mx, _my, 13, false);
        draw_set_colour(make_colour_rgb(232, 222, 176));
        draw_circle(_mx - 4, _my - 3, 2.4, false);
        draw_circle(_mx + 5, _my + 3, 3.4, false);
        draw_set_colour(c_white);
        // (The mountains are far away: at less than a third of their size, 320 wide.)
        var _sc = 0.3125;
        for (var _x = -380; _x < _w; _x += 320)
        {
            draw_sprite_ext(spr_xmas_bg_far, 0, _x - _cx * 0.1 + sprite_get_xoffset(spr_xmas_bg_far) * _sc, _h - 60 + sprite_get_yoffset(spr_xmas_bg_far) * _sc, _sc, _sc, 0, c_white, 1);
            draw_sprite_ext(spr_xmas_bg_near, 0, _x - _cx * 0.2 + sprite_get_xoffset(spr_xmas_bg_near) * _sc, _h - 27 + sprite_get_yoffset(spr_xmas_bg_near) * _sc, _sc, _sc, 0, c_white, 1);
        }
    };

    /// The edge of the slope on side _s (-1 left, 1 right): deep white snow with its blue shadow, then
    /// the level's own frozen earth.
    static draw_bank = function(_s, _cx, _cy)
    {
        var _edge = RACE_EDGE + 8, _tiles = ceil((view_w / 2 - 126) / 32) + 1;
        for (var _y = floor((_cy + RACE_HORIZON) / 32) * 32; _y < _cy + RACE_VIEW_H; _y += 32)
        {
            var _top = max(0, _cy + RACE_HORIZON - _y);
            for (var _k = 0; _k < _tiles; _k++)
            {
                var _x = (_s > 0) ? _edge + _k * 32 : -_edge - (_k + 1) * 32;
                if (_x - _cx > view_w || _x - _cx < -32) continue;
                // (A little less than the whole tile: its neighbour in the picture mustn't show at its edge.)
                draw_sprite_part_ext(spr_xmas_tiles, 0, ((abs(_y / 32 + _k) mod 2 == 0) ? 64 : 96) + 0.25, _top, 31.5, 32 - _top, _x - _cx, _y + _top - _cy, 32 / 31.5, 1, c_white, 1);
            }
        }
        var _cols = [make_colour_rgb(143, 189, 236), make_colour_rgb(246, 251, 255)];
        for (var _b = 0; _b < 2; _b++)
        {
            draw_primitive_begin(pr_trianglestrip);
            for (var _y = floor((_cy + RACE_HORIZON) / 10) * 10; _y <= _cy + RACE_VIEW_H + 10; _y += 10)
            {
                var _n = _y / 10, _yy = max(_y - _cy, RACE_HORIZON);
                var _in = RACE_SIDE + sin(_n * 0.37) * 5 + sin(_n * 0.9 + _s) * 3 - ((_b == 0) ? 5 : 0);
                var _out = _edge + ((_b == 0) ? 13 : 5) + sin(_n * 1.7) * 3;
                draw_vertex_colour(_s * _in - _cx, _yy, _cols[_b], 1);
                draw_vertex_colour(_s * _out - _cx, _yy, _cols[_b], 1);
            }
            draw_primitive_end();
        }
    };

    /// The banner over the slope at _y: its line on the snow (_flat), or what stands over it.
    static draw_banner = function(_y, _text, _cx, _cy, _flat)
    {
        _y -= _cy;
        if (_y < RACE_HORIZON || _y > RACE_VIEW_H + 140) return;
        var _ink = make_colour_rgb(42, 26, 48);
        if (_flat)
        {
            for (var _i = 0; _i < 22; _i++) for (var _k = 0; _k < 2; _k++)
            {
                draw_set_colour(((_i + _k) mod 2 == 0) ? make_colour_rgb(44, 70, 132) : c_white);
                draw_rectangle(-RACE_SIDE + _i * 16 - _cx, _y - 8 + _k * 8, -RACE_SIDE + _i * 16 + 15 - _cx, _y - 1 + _k * 8, false);
            }
            draw_set_colour(c_white);
            return;
        }
        for (var _s = -1; _s <= 1; _s += 2) draw_sprite_ext(spr_xmas_lamp, 0, _s * (RACE_SIDE + 8) - _cx, _y + 6, 1, 1, 0, c_white, 1);
        var _t = _y - 122;      // the sign's top: clear of the snakes at the start
        draw_set_colour(_ink);
        draw_roundrect_ext(-124 - _cx, _t - 2, 124 - _cx, _t + 36, 10, 10, false);
        draw_set_colour(make_colour_rgb(184, 124, 64));
        draw_roundrect_ext(-122 - _cx, _t, 122 - _cx, _t + 34, 8, 8, false);
        draw_set_colour(make_colour_rgb(138, 90, 44));
        draw_line_width(-116 - _cx, _t + 11, 116 - _cx, _t + 11, 1.3);
        draw_line_width(-116 - _cx, _t + 23, 116 - _cx, _t + 23, 1.3);
        // Snow on it, like the level's signs.
        for (var _b = 0; _b < 2; _b++)
        {
            draw_set_colour((_b == 0) ? make_colour_rgb(143, 189, 236) : make_colour_rgb(246, 251, 255));
            for (var _i = 0; _i <= 30; _i++) draw_circle(-120 + _i * 8 - _cx, _t + 1 - _b * 2, 4 + sin(_i * 0.9) * 1.8, false);
        }
        draw_set_colour(c_white);
        hud_text(-_cx, _t + 8, _text, 0.6, fa_center);
        for (var _s = -1; _s <= 1; _s += 2) xmas_lights(_s * (RACE_SIDE + 4) - _cx, _y - 92, _s * 122 - _cx, _t + 18, 8, 5);
        xmas_lights(-120 - _cx, _t + 36, -_cx, _t + 36, 6, 7);
        xmas_lights(-_cx, _t + 36, 120 - _cx, _t + 36, 6, 7);
    };

    /// Something on the slope. (A gate is green, and a present gone, once snake _p has had it.)
    static draw_thing = function(_o, _p, _cx, _cy)
    {
        var _x = _o.x - _cx, _y = _o.y - _cy, _a = haze(_y);
        if (_x < -100 || _x > view_w + 100) return;
        switch (_o.kind)
        {
            case "edge": draw_sprite_ext(_o.spr, 0, _x, _y, _o.size, 1, 0, c_white, _a); break;
            case "pine": draw_shadow(_x, _y, 22, _a); draw_sprite_ext(spr_xmas_pine, 0, _x, _y + 4, 1, 1, 0, c_white, _a); break;
            case "rock": draw_shadow(_x, _y, 26, _a); draw_sprite_ext(spr_xmas_rock, 0, _x, _y + 5, _o.size, _o.size, 0, c_white, _a); break;
            case "log": draw_shadow(_x, _y + 2, 50 * _o.size, _a); draw_sprite_ext(spr_xmas_log, 0, _x, _y + 6, _o.size, _o.size, 0, c_white, _a); break;
            case "tape": draw_tape(_o, _x, _y, _a); break;
            case "ramp": draw_sprite_ext(spr_xmas_ramp, 0, _x, _y, 1, 1, 0, c_white, _a); break;
            case "snowman":
                if (_o.hit_t > 0)
                {
                    draw_sprite_ext(spr_xmas_drift, 2, _x, _y, 1, 1.4, 0, c_white, _a);
                    draw_sprite_ext(spr_xmas_carrot, 0, _x + 4, _y - 4, 0.5, 0.5, 20, c_white, _a);
                    break;
                }
                draw_shadow(_x, _y, 20, _a);
                draw_sprite_ext(spr_xmas_snowman, 0, _x, _y + 5, 1, 1, 0, c_white, _a);
                break;
            case "gate":
                var _f = _o.two[_p.pid];       // red; green once snake _p has gone through
                draw_set_colour([make_colour_rgb(255, 90, 90), make_colour_rgb(80, 220, 110)][_f]);
                draw_set_alpha(0.45 * _a);
                draw_line_width(_x - 46, _y, _x + 46, _y, 3);
                draw_set_alpha(1);
                draw_set_colour(c_white);
                draw_sprite_ext(spr_xmas_gate, _f, _x - 48, _y, -1, 1, 0, c_white, _a);
                draw_sprite_ext(spr_xmas_gate, _f, _x + 48, _y, 1, 1, 0, c_white, _a);
                break;
            case "gift":
                if (_o.two[_p.pid] == 1) break;
                draw_shadow(_x, _y, 15, _a);
                draw_sprite_ext(spr_xmas_racegift, _o.item, _x, _y + 2 - abs(sin(t * 0.09 + _o.x)) * 2, 0.36, 0.36, 0, c_white, _a);
                break;
        }
    };

    /// The tape before a ramp, between two thin poles; once it's cut, its two ends flutter down onto the snow.
    static draw_tape = function(_o, _x, _y, _a)
    {
        var _n = 12, _seg = RACE_TAPE * 2 / _n, _top = _y - 23;
        for (var _s = -1; _s <= 1; _s += 2)
        {
            draw_shadow(_x + _s * RACE_TAPE, _y, 6, _a);
            draw_sprite_ext(spr_xmas_tapepole, 0, _x + _s * RACE_TAPE, _y, 1, 1, 0, c_white, _a);
        }
        if (_o.hit_t == 0)
        {
            var _pts = [];
            for (var _i = 0; _i <= _n; _i++) array_push(_pts, [_x - RACE_TAPE + _i * _seg, _top + dsin(_i / _n * 180) * 3 + sin(t * 0.12 + _i * 0.8) * 0.8]);
            draw_strip(_pts, _a);
            return;
        }
        var _q = min(1, (t - _o.hit_t) / 26), _fall = _q * _q * 80;
        for (var _s = -1; _s <= 1; _s += 2)
        {
            // (From the pole to where it was cut; first the snake pulls it along, down the slope.)
            var _px = _x + _s * RACE_TAPE, _py = _top, _len = abs(_s * RACE_TAPE - _o.vx), _pts = [[_px, _py]], _k = max(1, round(_len / _seg));
            for (var _i = 1; _i <= _k; _i++)
            {
                var _d = _fall + dsin(_q * 180) * _i * 3 + sin(t * 0.45 + _i) * 16 * (1 - _q);
                _px -= _s * dcos(_d) * _len / _k;
                _py += dsin(_d) * _len / _k;
                // (What reaches the snow lies on it.)
                var _floor = _y + 3 + sin(_i * 2.1) * 2;
                if (_py > _floor) { _px -= _s * (1 - dcos(_d)) * _len / _k * 0.8; _py = _floor; }
                array_push(_pts, [_px, _py]);
            }
            draw_strip(_pts, _a);
        }
    };

    /// A strip of black and yellow tape along the points _pts ([x, y] each).
    static draw_strip = function(_pts, _a)
    {
        var _ink = make_colour_rgb(42, 26, 48), _yellow = make_colour_rgb(255, 194, 26);
        for (var _l = 0; _l < 2; _l++) for (var _i = 1; _i < array_length(_pts); _i++)
        {
            var _p = _pts[_i - 1], _q = _pts[_i], _col = (_l == 0 || _i mod 2 == 0) ? _ink : _yellow, _h = (_l == 0) ? 2.6 : 1.8, _w = (_l == 0) ? 0 : 1.2;
            draw_primitive_begin(pr_trianglestrip);
            draw_vertex_colour(_p[0] + _w, _p[1] - _h, _col, _a);
            draw_vertex_colour(_p[0] - _w, _p[1] + _h, _col, _a);
            draw_vertex_colour(_q[0] + _w, _q[1] - _h, _col, _a);
            draw_vertex_colour(_q[0] - _w, _q[1] + _h, _col, _a);
            draw_primitive_end();
        }
    };

    static draw_shadow = function(_x, _y, _r, _a = 1)
    {
        draw_set_colour(make_colour_rgb(52, 74, 150));
        draw_set_alpha(0.35 * _a);
        draw_ellipse(_x - _r, _y - _r * 0.3, _x + _r, _y + _r * 0.4, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// What stands over snake _p, with tags.
    static tag_of = function(_p) { return label(_p.pid); };

    static draw_rider = function(_p, _cx, _cy)
    {
        var _x = _p.x - _cx, _y = _p.y - _cy;
        if (_y < RACE_HORIZON || _y > RACE_VIEW_H + 90) return;
        var _a = haze(_y - 30);         // (its body is behind it: that mustn't lie on the mountains)
        var _skin = obj_game.xmas.snakes[_p.who], _board = (_p.who == ARI) ? spr_xmas_ariboard : spr_xmas_board;
        if (_p.crash_t > 0)
        {
            // Off its board, seeing stars: the face it makes when it's hurt.
            draw_shadow(_x, _y, 22, _a);
            draw_sprite_ext(_board, _p.who, _x + _p.face * 34, _y - 6, 1, 1, _p.face * 62, c_white, _a);
            xmas_draw_snake(_p.who, _x, _y - 8, _p.face * -70, _p.face, 3, 1, undefined, 7, 0, _a);
            draw_set_colour(make_colour_rgb(255, 220, 60));
            for (var _i = 0; _i < 3; _i++)
            {
                var _sx = _x + dcos(t * 7 + _i * 120) * 20, _sy = _y - 40 + dsin(t * 7 + _i * 120) * 6;
                draw_triangle(_sx - 4, _sy + 2, _sx + 4, _sy + 2, _sx, _sy - 5, false);
                draw_triangle(_sx - 4, _sy - 2, _sx + 4, _sy - 2, _sx, _sy + 5, false);
            }
            draw_set_colour(c_white);
            return;
        }
        if (_p.safe_t > 0 && (_p.safe_t div 4) mod 2 == 0) return;
        // The board's shadow stays on the snow while it flies.
        var _z = _p.z * 0.7, _dx = dsin(_p.ang) * 16, _dy = dcos(_p.ang) * 16;
        draw_sprite_ext(spr_xmas_board, 0, _x - _dx + 3 + _z * 0.15, _y - _dy + 8, 1, 1, _p.ang, make_colour_rgb(20, 30, 90), 0.3 * _a);
        // A boosting snake glows in its colour, as in the levels.
        if (_p.boost_t > 0)
        {
            draw_set_colour(_skin.colour);
            draw_set_alpha(0.35 + 0.15 * sin(t * 0.8));
            draw_circle(_x, _y - _z - 4, 24, false);
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
        if (_p.trick_t > 0)
        {
            // A trick: curled up into its ball, while the board turns all the way round it.
            var _turn = (1 - _p.trick_t / RACE_TRICK) * 360 * _p.face;
            draw_sprite_ext(_board, _p.who, _x - _dx * 0.6, _y - _z - _dy * 0.6, 1, 1, _p.ang + _turn, c_white, _a);
            draw_sprite_ext(_skin.ball, 0, _x - _dx * 0.6, _y - _z - _dy * 0.6 - 6, 1, 1, -_turn, c_white, _a);
            return;
        }
        // Its tail: up over its back, then down into the snow.
        var _dt = RACE_TAIL_UP + RACE_TAIL_IN - _p.dig_t, _up = 0, _in = 0;
        if (_p.dig_t > RACE_TAIL_IN) _up = dsin(90 * min(1, _dt / 7));
        else if (_p.dig_t > 0)
        {
            _up = max(0, 1 - (_dt - RACE_TAIL_UP + 1) / 3);
            _in = (_up > 0) ? 0 : min(1, _p.dig_t / 8);
        }
        _up = max(_up, _p.wave);
        var _f = (_p.air != "" || _p.boost_t > 0 || _p.hit_t > 0 || has_won(_p)) ? 2 : ((t mod 170 < 8) ? 1 : 0);
        draw_sprite_ext(_board, _p.who, _x - _dx, _y - _z - _dy + 4, 1, 1, _p.ang, c_white, _a);
        xmas_draw_snake(_p.who, _x, _y - _z, _p.ang, _p.face, _f, 1, _p.angs, _p.tuck ? 8 : 9, (_p.party_t > 0) ? 28 * dcos(_p.ang) : (_p.tuck ? 44 : 28), _a, _up, _in, _p.flap);
        if (_in > 0) draw_dug(_x - dsin(_p.ang) * (55 + 8 * _in), _y - dcos(_p.ang) * (55 + 8 * _in), _in, _a);
        // (In a blizzard's cold.)
        if (_p.slow_t > 0) for (var _i = 0; _i < 6; _i++) draw_sprite_ext(spr_xmas_flake, 0, _x - _dx + dcos(t * 5 + _i * 60) * 24, _y - _z - _dy + dsin(t * 5 + _i * 60) * 30, 0.8, 0.8, t * 4, c_white, _a * min(1, _p.slow_t / 20));
        if (tags) hud_text(_x - _dx * 4.7, _y - _z - _dy * 4.7 - 10, tag_of(_p), tag_size, fa_center, _skin.colour, _a);
    };

    /// The little hole a tail makes in the snow at (_x, _y), and the snow heaped up behind it.
    static draw_dug = function(_x, _y, _in, _a)
    {
        draw_set_alpha(_a * _in * 0.8);
        draw_set_colour(make_colour_rgb(84, 120, 192));
        draw_ellipse(_x - 9, _y - 5, _x + 9, _y + 4, false);
        draw_set_alpha(_a * _in);
        for (var _l = 0; _l < 2; _l++)
        {
            draw_set_colour((_l == 0) ? make_colour_rgb(143, 189, 236) : c_white);
            for (var _i = 0; _i < 5; _i++) draw_circle(_x - 9 + _i * 4.5, _y - 3 - _l * 1.5 - dsin(_i * 45) * 4, 3 + (_i mod 2), false);
        }
        draw_set_colour(c_white);
        draw_set_alpha(1);
    };

    /// Snake _p's HUD, _w wide from _ox on, laid out like the levels' HUD: in its half, or (_all) on the
    /// whole screen, with the candy cane on the right.
    static draw_hud = function(_p, _ox, _w = 320, _all = false)
    {
        var _g = obj_game;
        var _sn = _g.xmas.snakes[_p.who], _other = riders[1 - _p.pid];
        var _gold = make_colour_rgb(255, 230, 120);
        var _left = _all || _p.pid == 0;
        var _m = _ox + _w / 2, _s = 320 / RACE_VIEW_W, _x = _ox + (_left ? 10 : 18);
        // Its place, in the top corner (the time is between the halves).
        if (phase != "ready")
        {
            var _lead = _p.time >= 0 ? (_other.time < 0 || _p.time <= _other.time) : (_other.time < 0 && _p.y >= _other.y);
            var _px = _left ? 10 : 630, _al = _left ? fa_left : fa_right;
            hud_text(_px, 6, _lead ? "1ST" : "2ND", 0.62, _al, _lead ? _gold : c_white);
        }
        // Its head and its speed, bottom left.
        draw_sprite_ext(_sn.head, 0, _x + 14, 340, 0.75, 0.75, 0, c_white, 1);
        hud_text(_x + 34, 328, string(round(_p.v * 14)) + " KM/H", 0.42);
        // Its present and the key for it, bottom right.
        var _ix = _ox + _w - (_all ? 72 : 36);
        draw_set_colour(make_colour_rgb(20, 24, 60));
        draw_set_alpha(0.6);
        draw_roundrect(_ix - 18, 316, _ix + 18, 352, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        if (_p.item >= 0)
        {
            var _sc = 0.85 + max(0, _p.item_t - 24) * 0.035;
            draw_sprite_ext(spr_xmas_item, _p.item, _ix, 334, _sc, _sc, 0, c_white, 1);
            hud_text(_ix, 301, xmas_first_key(key_set(_p), "tongue"), 0.28, fa_center, _gold);
            if (_p.item_t > 0) draw_sparkle(_ix, 334, 1 - _p.item_t / 40);
        }
        // The other snake, when it's out of this view: where, and how far.
        var _oy = (_other.y - _p.cam_y) * _s, _far = round(abs(_other.y - _p.y) / 20), _up = _oy < (RACE_HORIZON + 45) * _s;
        if (phase == "go" && _other.time < 0 && _p.time < 0 && (_up || _oy > 384))
        {
            var _ax = clamp(_m + (_other.x - _p.cam_x) * _s, _ox + 100, _ox + _w - 100), _ay = _up ? 61 : 330;
            draw_set_colour(make_colour_rgb(16, 26, 64));
            draw_triangle(_ax - 9, _ay + (_up ? -10 : 10), _ax + 9, _ay + (_up ? -10 : 10), _ax, _ay + (_up ? -21 : 21), false);
            draw_set_colour(_g.xmas.snakes[_other.who].colour);
            draw_triangle(_ax - 6, _ay + (_up ? -12 : 12), _ax + 6, _ay + (_up ? -12 : 12), _ax, _ay + (_up ? -19 : 19), false);
            draw_set_colour(c_white);
            draw_sprite_ext(_g.xmas.snakes[_other.who].head, 0, _ax, _ay + 2, 0.55, 0.55, 0, c_white, 1);
            hud_text(_ax + 16, _ay - 6, string(_far) + " M", 0.3);
        }
        // A snowball or a blizzard on its way to this snake.
        for (var _i = 0; _i < array_length(balls) + array_length(storms); _i++)
        {
            var _snow = _i >= array_length(balls), _b = _snow ? storms[_i - array_length(balls)] : balls[_i];
            if (_b.to != _p.pid || (_snow && (_b.hit || (_b.y - _p.y) * _b.dir > 60))) continue;
            var _by = clamp((_b.y - _p.cam_y) * _s, 100, 300);
            if ((t div 6) mod 2 == 0) hud_text(clamp(_m + (_b.x - _p.cam_x) * _s, _ox + 30, _ox + _w - 30), _by - 26, "!", 0.8, fa_center, _snow ? make_colour_rgb(120, 215, 255) : make_colour_rgb(255, 90, 90));
        }
        if (_p.party_t > 0)
        {
            // (Higher up, clear of the victory lap.)
            if (_p.note_t > 0) hud_text(_m, 88, _p.note, 0.5, fa_center, _p.note_col, min(1, _p.note_t / 15));
            else hud_text(_m, 88, race_time(_p.time), 0.5, fa_center, _gold);
        }
        else if (_p.note_t > 0) hud_text(_m, 176 - (1 - min(1, _p.note_t / 30)) * 14, _p.note, 0.5, fa_center, _p.note_col, min(1, _p.note_t / 15));
        if (phase == "ready")
        {
            if (t < 30) hud_text(_m, 196, "GET READY!", 0.6, fa_center);
            else hud_text(_m, 186, string(3 - (t - 30) div 50), 1.5 - ((t - 30) mod 50) * 0.012, fa_center, _gold);
        }
    };

    /// Sparks fly out of a box at (_x, _y): a new present is in it. _q: 0 at the start, 1 at the end.
    static draw_sparkle = function(_x, _y, _q)
    {
        var _r = 18 + _q * 12;
        draw_set_colour(c_white);
        draw_set_alpha(max(0, 0.9 - _q * 4));
        draw_roundrect(_x - 18, _y - 18, _x + 18, _y + 18, false);
        draw_set_colour(make_colour_rgb(255, 230, 120));
        draw_set_alpha(1 - _q);
        for (var _i = 0; _i < 2; _i++) draw_roundrect(_x - _r + _i, _y - _r + _i, _x + _r - _i, _y + _r - _i, true);
        for (var _i = 0; _i < 10; _i++)
        {
            var _d = _i * 36 + 12, _f = 14 + (_i mod 3) * 5 + _q * 20, _z = (4 + (_i mod 2) * 2.5) * (1 - _q);
            var _sx = _x + dcos(_d) * _f, _sy = _y + dsin(_d) * _f;
            draw_set_colour((_i mod 2 == 0) ? c_white : make_colour_rgb(255, 230, 120));
            draw_triangle(_sx - _z, _sy, _sx, _sy - _z * 0.3, _sx, _sy + _z * 0.3, false);
            draw_triangle(_sx + _z, _sy, _sx, _sy - _z * 0.3, _sx, _sy + _z * 0.3, false);
            draw_triangle(_sx, _sy - _z, _sx - _z * 0.3, _sy, _sx + _z * 0.3, _sy, false);
            draw_triangle(_sx, _sy + _z, _sx - _z * 0.3, _sy, _sx + _z * 0.3, _sy, false);
        }
        draw_set_alpha(1);
        draw_set_colour(c_white);
    };

    /// Between the halves: the time, and a candy cane that shows how far down each snake is. (With one
    /// view on the whole screen the cane is at _x, on the right.)
    static draw_middle = function(_x = 320)
    {
        draw_set_colour(make_colour_rgb(16, 26, 64));
        if (_x == 320) draw_rectangle(318, 0, 321, 360, false);
        draw_roundrect_ext(_x - 7, 38, _x + 7, 330, 12, 12, false);
        draw_set_colour(c_white);
        draw_rectangle(_x - 5, 42, _x + 4, 326, false);
        draw_set_colour(make_colour_rgb(226, 40, 60));
        for (var _y = 42; _y < 320; _y += 16)
        {
            draw_triangle(_x - 5, _y + 7, _x + 4.5, _y, _x + 4.5, _y + 8, false);
            draw_triangle(_x - 5, _y + 7, _x + 4.5, _y + 8, _x - 5, _y + 15, false);
        }
        draw_set_colour(c_white);
        hud_text(320, 8, race_time((phase == "ready") ? 0 : ((end_t > 0) ? max(riders[0].time, riders[1].time) : t)), 0.5, fa_center);
        draw_sprite_ext(spr_xmas_cup, 0, _x, 352, 0.5, 0.5, 0, c_white, 1);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = riders[_i];
            var _y = 52 + clamp(_p.y / RACE_LEN, 0, 1) * 258, _s = (_i == 0) ? 1 : -1;
            draw_sprite_ext(obj_game.xmas.snakes[_p.who].head, 0, _x - _s * 15, _y, _s * 0.55, 0.55, 0, c_white, 1);
        }
    };

    /// The results, like the end of Winter Wonderland.
    static draw_over = function()
    {
        if (!draw_results((winner == 2) ? "A DEAD HEAT!" : obj_game.xmas.snakes[riders[winner].who].name + " WINS!", "RACE AGAIN", tally())) return;
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = riders[_i];
            draw_result(_i, _p.who, winner == _i || winner == 2, _p.time < 0, (_p.time < 0) ? "STILL UP THERE..." : race_time(_p.time));
        }
    };

    /// _steps as a time: 1:02.45
    static race_time = function(_steps)
    {
        var _c = floor(max(0, _steps) * 100 / 60);
        var _sec = (_c div 100) mod 60, _h = _c mod 100;
        return string(_c div 6000) + ":" + ((_sec < 10) ? "0" : "") + string(_sec) + "." + ((_h < 10) ? "0" : "") + string(_h);
    };

    build();
    for (var _i = 0; _i < 2; _i++) camera(riders[_i]);
}
