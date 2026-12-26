/// DOWNHILL HISS: the snowboard race of the HISS-MAS GAMES (see scr_xmas_games), for two snakes on
/// one PC. Seen from above, down the screen; the screen splits left and right, one half a snake.
/// It looks like Winter Wonderland: the game's own snakes, night sky, mountains, ground and trees.
///
/// The whole race is one struct, obj_game.xmas.race (HissRace), played while obj_game's state is
/// "xrace". Nothing of it is in a room: it moves its own things and draws them over the screen.
/// In the race x is 0 in the middle of the slope, and y grows down it (RACE_LEN is the finish).
///
/// Turn with Left / Right; Down tucks (faster, but turns less); Jump hops over logs, rocks and
/// penguins, and in the air off a ramp does a trick; Tongue uses a present:
///     0 a snowball that chases the other snake (a jump at the right moment dodges it)
///     1 a gust of speed
///     2 a snow cloud over the other snake's view
/// The snake behind gets the better presents, so a race stays close.
#macro RACE_LEN 19000           // how long the slope is (a bit over a minute)
#macro RACE_SIDE 176            // half the width of the slope; deep snow after it
#macro RACE_EDGE 194            // no snake gets further out than this
#macro RACE_VIEW_W 400          // what each half shows of the slope (320 x 360 of the HUD's units)
#macro RACE_VIEW_H 450
#macro RACE_HORIZON 88         // the sky and the mountains take this much of the top of the view
#macro RACE_ROW 200             // the things on the slope are kept in rows this high
#macro RACE_BASE 5.0            // speed straight down
#macro RACE_TUCK 6.3            // ... tucked
#macro RACE_BOOST 8.4           // ... boosted
#macro RACE_TRICK 28            // steps a trick takes
#macro RACE_WAIT 900            // steps the second snake still has once the first is down

/// Starts a race (obj_game), from its card or for another go.
function xmas_race_start()
{
    with (obj_game)
    {
        xmas_race_free();
        xmas.race = new HissRace(character, irandom(1000000));
        state = "xrace";
        play_music("mus_xmas.ogg");
        if (music_id != -1)
        {
            audio_sound_gain(music_id, music_gain(), 0);
            audio_sound_pitch(music_id, 1.12);      // (a little faster: it's a race)
        }
    }
}

/// Frees what the last race made.
function xmas_race_free()
{
    with (obj_game)
    {
        if (is_undefined(xmas.race)) return;
        for (var _i = 0; _i < 2; _i++) if (surface_exists(xmas.race.surf[_i])) surface_free(xmas.race.surf[_i]);
        xmas.race = undefined;
    }
}

/// One step of the state "xrace" (obj_game). _pause: P, Esc or Start was pressed.
function xmas_race_step(_menu, _pause)
{
    var _g = obj_game, _r = _g.xmas.race;
    var _quit = false;
    if (_r.paused)
    {
        if (keyboard_check_pressed(ord("Q"))) _quit = true;
        else if (_pause || enter_pressed()) { _r.paused = false; audio_resume_all(); }
    }
    else if (_r.phase == "over")
    {
        _r.over_t++;
        // (Not straight away: Enter's helpers, Space and A, are Jump too.)
        if (_r.over_t > 70)
        {
            if (_menu.back) _quit = true;
            else if (_menu.ok) { _g.play_sfx(_g.sfx.select); xmas_race_start(); return; }
        }
        _r.move_bits();
    }
    else if (_pause) { _r.paused = true; audio_pause_all(); }
    else _r.step();
    if (_quit)
    {
        audio_resume_all();
        xmas_race_free();
        xmas_games_back();
    }
}

/// Draws the race over the whole screen (obj_game's Draw GUI, 640 x 360).
function xmas_race_draw() { obj_game.xmas.race.draw(); }

/// A race. _first: player 1's snake (0 Peto, 1 Sockee); _seed: makes the slope, so the same number
/// is the same slope.
function HissRace(_first, _seed) constructor
{
    seed = _seed;
    phase = "ready";            // ready (3, 2, 1) | go | over (the results)
    t = 0;                      // steps in this phase
    over_t = 0;
    paused = false;
    winner = -1;                // the player (0 or 1) who won; 2: a dead heat
    end_t = 0;                  // steps since both were down
    first_t = 0;                // steps since the first one was
    surf = [-1, -1];
    balls = [];                 // snowballs: { x, y, to, life }
    bits = [];                  // snow and sparks flying: { x, y, vx, vy, life, full, size, col }
    bump_t = 0;
    riders = [];
    for (var _i = 0; _i < 2; _i++)
    {
        array_push(riders,
        {
            pid: _i, who: (_i == 0) ? _first : 1 - _first,
            x: (_i == 0) ? -50 : 50, y: 0, z: 0,
            ang: 0,             // where the board points: 0 straight down, more is to the right
            v: 0, vz: 0, kick: 0,
            air: "",            // "" on the snow | "hop" | "ramp"
            trick_t: 0, tricks: 0,
            face: (_i == 0) ? 1 : -1,           // the way its head looks: 1 right, -1 left
            angs: array_create(14, 0),          // where the board pointed in the last steps (its body follows)
            crash_t: 0, safe_t: 0, boost_t: 0, fog_t: 0, icy: false, tuck: false,
            streak: 0, item: -1, item_t: 0,
            time: -1,           // its time in steps, once it's down
            cam_x: 0, cam_y: 0, shake: 0,
            trail: [], note: "", note_t: 0, note_col: c_white,
        });
    }

    // ---------- The slope ----------

    rows = array_create(RACE_LEN div RACE_ROW + 8);
    for (var _i = 0; _i < array_length(rows); _i++) rows[_i] = [];

    /// Puts a thing on the slope. two: what each snake did with it (a gate passed, a present taken).
    static put = function(_kind, _x, _y, _size = 1)
    {
        var _o = { kind: _kind, x: _x, y: _y, size: _size, hit_t: 0, vx: 0, two: [0, 0], spr: -1 };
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
        var _kinds = ["slalom", "forest", "logs", "ramps", "ice", "penguins"];
        var _bag = [], _last = "", _n = 0;
        var _y = 650;
        while (_y < RACE_LEN - 1500)
        {
            // Each kind once, in a new order every time; the first is always the gates.
            if (array_length(_bag) == 0) _bag = array_shuffle(_kinds);
            var _k = array_pop(_bag);
            if (_n == 0) _k = "slalom";
            else if (_k == _last) { array_insert(_bag, 0, _k); _k = array_pop(_bag); }
            _last = _k;
            _y = part(_k, _y);
            // A row of presents after every other part.
            if (_n mod 2 == 0)
            {
                for (var _i = -1; _i <= 1; _i++) put("gift", clamp(way(_y) + _i * 70, -156, 156), _y);
                _y += 170;
            }
            _n++;
        }
        // The last stretch: gates in a straight line.
        var _gx = way(_y);
        while (_y < RACE_LEN - 300) { put("gate", _gx, _y, _n); _gx = clamp(_gx + random_range(-40, 40), -100, 100); _y += 190; _n++; }
        for (var _i = 0; _i < array_length(rows); _i++) array_sort(rows[_i], function(_a, _b) { return sign(_a.y - _b.y); });
        randomise();
    };

    /// Builds a part of the slope from _y down. Returns where it ends.
    static part = function(_kind, _y)
    {
        switch (_kind)
        {
            case "slalom":
                var _s = choose(-1, 1);
                for (var _i = 0; _i < 7; _i++)
                {
                    put("gate", clamp(way(_y) * 0.7 + _s * 52, -118, 118), _y, _i);
                    if (_i mod 2 == 0) put("pine", -_s * random_range(158, 168), _y + 80, 0.9);
                    _s = -_s;
                    _y += 185;
                }
                return _y + 40;

            case "forest":
                repeat (19)
                {
                    scatter("pine", _y);
                    scatter(choose("pine", "pine", "rock", "snowman"), _y + 26, 56);
                    _y += 58;
                }
                return _y + 90;

            case "logs":
                // Some rows leave a gap; the others have to be jumped.
                for (var _i = 0; _i < 5; _i++)
                {
                    var _gap = (_i mod 2 == 0) ? irandom(2) : -1;
                    for (var _k = 0; _k < 3; _k++) if (_k != _gap) put("log", -117 + _k * 117, _y + (_k mod 2) * 5);
                    if (_gap >= 0) scatter("pine", _y + 120);
                    _y += 270;
                }
                return _y;

            case "ramps":
                repeat (2)
                {
                    var _w = way(_y), _side = (_w > 0) ? -1 : 1;
                    put("ramp", clamp(_w + _side * 84, -122, 122), _y);
                    if (abs(_w) < 36) put("ramp", clamp(_w - _side * 84, -122, 122), _y);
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

            case "penguins":
                for (var _i = 0; _i < 6; _i++)
                {
                    var _v = ((_i mod 2 == 0) ? 1 : -1) * random_range(0.9, 1.5);
                    var _x = random_range(-165, -70);
                    for (var _k = 0; _k < 3; _k++) put("penguin", _x + _k * 118, _y).vx = _v;
                    _y += 165;
                }
                return _y + 60;
        }
        return _y;
    };

    // ---------- Playing ----------

    /// Snow (or sparks) flies up at (_x, _y).
    static puff = function(_x, _y, _n, _col = c_white, _force = 2.4)
    {
        repeat (_n)
        {
            if (array_length(bits) > 260) return;
            var _d = random(360), _f = random_range(0.3, 1) * _force, _l = irandom_range(16, 34);
            array_push(bits, { x: _x, y: _y, vx: lengthdir_x(_f, _d), vy: lengthdir_y(_f, _d) - 1, life: _l, full: _l, size: random_range(1.5, 4), col: _col });
        }
    };

    static move_bits = function()
    {
        for (var _i = array_length(bits) - 1; _i >= 0; _i--)
        {
            var _b = bits[_i];
            _b.x += _b.vx;
            _b.y += _b.vy;
            _b.vy += 0.08;
            if (--_b.life <= 0) array_delete(bits, _i, 1);
        }
    };

    /// A word over snake _p's half.
    static tell = function(_p, _text, _col = c_white, _time = 70) { _p.note = _text; _p.note_t = _time; _p.note_col = _col; };

    static sound = function(_name) { obj_game.play_sfx(obj_game.sfx[$ _name]); };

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
        _p.streak = 0;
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
        // The penguins cross the slope, to and fro. (A knocked one slides off and comes back.)
        var _seen = min(riders[0].y, riders[1].y) - 400, _far = max(riders[0].y, riders[1].y) + 600;
        for (var _i = max(0, _seen div RACE_ROW); _i <= min(array_length(rows) - 1, _far div RACE_ROW); _i++)
        {
            var _row = rows[_i];
            for (var _k = 0; _k < array_length(_row); _k++)
            {
                var _o = _row[_k];
                if (_o.hit_t > 0) _o.hit_t--;
                if (_o.kind != "penguin") continue;
                _o.x += (_o.hit_t > 0) ? sign(_o.vx) * 5 : _o.vx;
                if (abs(_o.x) > RACE_SIDE && _o.hit_t <= 0) { _o.x = clamp(_o.x, -RACE_SIDE, RACE_SIDE); _o.vx = -sign(_o.x) * abs(_o.vx); }
                if (_o.hit_t > 0) _o.x = clamp(_o.x, -RACE_EDGE - 6, RACE_EDGE + 6);
            }
        }
        for (var _i = 0; _i < 2; _i++) move(riders[_i]);
        meet();
        move_balls();
        move_bits();

        if (phase != "go") return;
        var _a = riders[0], _b = riders[1];
        if (_a.time >= 0 || _b.time >= 0) first_t++;
        if (_a.time >= 0 && _b.time >= 0) end_t++;
        if (end_t < 110 && first_t < RACE_WAIT) return;
        phase = "over";
        balls = [];
        if (_a.time >= 0 && _b.time >= 0 && _a.time == _b.time) winner = 2;
        else winner = (_b.time < 0 || (_a.time >= 0 && _a.time < _b.time)) ? 0 : 1;
        if (winner < 2) xmas_games_won(riders[winner].who);
        sound("boss_win");
    };

    /// One step of snake _p.
    static move = function(_p)
    {
        var _in = read_controls(_p.pid, 2);
        var _playing = phase == "go" && _p.time < 0;
        if (_p.note_t > 0) _p.note_t--;
        if (_p.shake > 0) _p.shake--;
        if (_p.item_t > 0) _p.item_t--;
        if (_p.fog_t > 0) _p.fog_t--;
        if (_p.safe_t > 0) _p.safe_t--;
        if (_p.crash_t > 0)
        {
            _p.crash_t--;
            if (_p.crash_t == 0) { _p.safe_t = 75; _p.v = 2; _p.ang = 0; }
            camera(_p);
            return;
        }

        // Turning, and the speed.
        var _turn = _playing ? (_in.right - _in.left) : 0;
        _p.tuck = _playing && _in.down && _p.air == "";
        var _rate = 3.4;
        if (_p.air != "") _rate = 1.8; else if (_p.icy) _rate = 0.7; else if (_p.tuck) _rate = 1.7;
        if (_turn != 0) _p.ang = clamp(_p.ang + _turn * _rate, -62, 62);
        else if (!_p.icy && _p.air == "") _p.ang = approach(_p.ang, 0, 1.3);
        var _aim = 0;
        if (_playing)
        {
            _aim = (_p.tuck ? RACE_TUCK : RACE_BASE) + 0.12 * min(_p.streak, 6);
            if (_p.icy) _aim += 0.8;
            if (_p.boost_t > 0) { _aim = RACE_BOOST; _p.boost_t--; }
            _aim *= 0.5 + 0.5 * dcos(_p.ang);
            if (abs(_p.x) > RACE_SIDE && _p.air == "") _aim *= 0.6;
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

        // Its present.
        if (_playing && _in.tongue && _p.item >= 0 && _p.item_t == 0) use(_p);

        touch(_p, _from);

        // Its tracks, and the snow it throws up in a turn.
        if (t mod 3 == 0 && _p.v > 0.5)
        {
            array_push(_p.trail, { x: _p.x, y: _p.y, on: _p.air == "" });
            if (array_length(_p.trail) > 60) array_delete(_p.trail, 0, 1);
        }
        if (_p.air == "" && abs(_p.ang) > 30 && _p.v > 2 && t mod 2 == 0) puff(_p.x - sign(_p.ang) * 8, _p.y, 1, c_white, 1.6);
        if (_p.boost_t > 0 && t mod 2 == 0) puff(_p.x, _p.y - 8, 1, make_colour_rgb(255, 220, 60), 1.6);

        // The finish.
        if (_playing && _p.y >= RACE_LEN)
        {
            _p.time = t;
            _p.boost_t = 0;
            _p.fog_t = 0;
            var _first = riders[1 - _p.pid].time < 0;
            tell(_p, _first ? "FIRST!" : "FINISHED!", make_colour_rgb(255, 230, 120), 160);
            sound(_first ? "oneup" : "right");
            for (var _i = -2; _i <= 2; _i++) puff(_i * 60, RACE_LEN, 14, make_colour_hsv(irandom(255), 170, 255), 4);
        }
        camera(_p);
    };

    static camera = function(_p)
    {
        _p.cam_x = lerp(_p.cam_x, clamp(_p.x * 0.6, -76, 76), 0.12);
        _p.cam_y = _p.y - RACE_HORIZON - 74 - _p.z * 0.35;        // (high in the air, the view rises a little)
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
                        if (_cross && _dx < 56 && _p.z < 8 && _p.safe_t == 0) { crash(_p, 44, "JUMP!"); return; }
                        break;
                    case "snowman":
                        // It goes to pieces, and comes together again later.
                        if (_o.hit_t == 0 && _dx < 21 && _dy < 11 && _p.z < 38 && _p.safe_t == 0)
                        {
                            _o.hit_t = 500;
                            _p.v *= 0.4;
                            _p.boost_t = 0;
                            _p.shake = 6;
                            puff(_o.x, _o.y - 16, 30, c_white, 3.4);
                            sound("smash");
                            tell(_p, "SORRY, SNOWMAN!");
                        }
                        break;
                    case "penguin":
                        if (_o.hit_t == 0 && _dx < 17 && _dy < 11 && _p.z < 20 && _p.safe_t == 0)
                        {
                            _o.hit_t = 60;
                            if (_p.x != _o.x) _o.vx = abs(_o.vx) * sign(_o.x - _p.x);
                            _p.v *= 0.5;
                            _p.boost_t = 0;
                            puff(_o.x, _o.y - 8, 12);
                            sound("croak");
                            tell(_p, "HONK!");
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
                    case "gate":
                        if (!_cross) break;
                        if (_dx < 46)
                        {
                            _o.two[_p.pid] = 1;
                            _p.streak++;
                            sound("gem");
                            if (_p.streak mod 3 == 0) { _p.boost_t = max(_p.boost_t, 24); tell(_p, string(_p.streak) + " IN A ROW!", make_colour_rgb(255, 230, 120), 50); }
                        }
                        else _p.streak = 0;
                        break;
                    case "gift":
                        if (_o.two[_p.pid] == 0 && _dx < 24 && _dy < 16 && _p.z < 30)
                        {
                            _o.two[_p.pid] = 1;
                            puff(_o.x, _o.y - 10, 12, make_colour_rgb(255, 120, 130));
                            if (_p.item < 0) { _p.item = present(_p); _p.item_t = 16; sound("pop"); }
                        }
                        break;
                }
            }
        }
    };

    /// The present snake _p gets: more often a gust of speed when it's behind.
    static present = function(_p)
    {
        var _behind = riders[1 - _p.pid].y - _p.y;
        var _n = irandom(99);
        if (_behind > 250) return (_n < 60) ? 1 : ((_n < 85) ? 0 : 2);
        if (_behind < -250) return (_n < 15) ? 1 : ((_n < 50) ? 0 : 2);
        return (_n < 34) ? 1 : ((_n < 67) ? 0 : 2);
    };

    static use = function(_p)
    {
        var _to = riders[1 - _p.pid];
        var _what = _p.item;
        _p.item = -1;
        if (_what == 1) { _p.boost_t = 100; sound("charge"); tell(_p, "WHOOSH!", make_colour_rgb(255, 230, 120), 50); }
        else if (_to.time >= 0) sound("rebound");      // (the other one is down already)
        else if (_what == 0) { array_push(balls, { x: _p.x, y: _p.y, to: _to.pid, life: 420 }); sound("throw_"); }
        else { _to.fog_t = 260; sound("hiss"); tell(_to, "SNOW CLOUD!", make_colour_rgb(190, 210, 255)); }
    };

    /// The two snakes touch: each is pushed aside.
    static meet = function()
    {
        var _a = riders[0], _b = riders[1];
        if (phase != "go" || bump_t > 0 || _a.crash_t > 0 || _b.crash_t > 0 || abs(_a.z - _b.z) > 16) return;
        if (abs(_a.x - _b.x) > 26 || abs(_a.y - _b.y) > 18) return;
        var _s = (_a.x < _b.x) ? -1 : 1;
        _a.kick = _s * 4;
        _b.kick = -_s * 4;
        bump_t = 20;
        puff((_a.x + _b.x) / 2, (_a.y + _b.y) / 2, 8);
        sound("bonk");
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
            if (_gone || --_b.life <= 0 || _p.time >= 0) array_delete(balls, _i, 1);
        }
    };

    // ---------- Drawing: with the game's own snakes, ground, scenery and night sky ----------

    static draw = function()
    {
        // Each half on a surface of its own, twice the size of the HUD's units: sharp at 1280 x 720.
        for (var _i = 0; _i < 2; _i++)
        {
            if (!surface_exists(surf[_i])) surf[_i] = surface_create(640, 720);
            var _m = matrix_get(matrix_world);
            surface_set_target(surf[_i]);
            matrix_set(matrix_world, matrix_build(0, 0, 0, 0, 0, 0, 640 / RACE_VIEW_W, 640 / RACE_VIEW_W, 1));
            draw_slope(riders[_i]);
            surface_reset_target();
            matrix_set(matrix_world, _m);
            // (Without blending: what is see-through in it was blended with the snow already.)
            gpu_set_blendenable(false);
            draw_surface_ext(surf[_i], _i * 320, 0, 0.5, 0.5, 0, c_white, 1);
            gpu_set_blendenable(true);
        }
        if (phase == "over") { draw_over(); return; }
        if (!paused) for (var _i = 0; _i < 2; _i++) draw_hud(riders[_i], _i * 320);
        draw_middle();
        if (!paused) return;
        draw_set_colour(c_black);
        draw_set_alpha(0.5);
        draw_rectangle(0, 0, 640, 360, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        hud_text(320, 150, "PAUSED", 0.9, fa_center);
        body_text(320, 200, "P: carry on    Q: back to the Hiss-mas Games", c_white, fa_center);
    };

    /// The slope as snake _p sees it, coming down from the mountains at the top of the view.
    static draw_slope = function(_p)
    {
        var _cx = _p.cam_x - RACE_VIEW_W / 2 + ((_p.shake > 0) ? irandom_range(-3, 3) : 0);
        var _cy = _p.cam_y + ((_p.shake > 0) ? irandom_range(-3, 3) : 0);
        var _bottom = _cy + RACE_VIEW_H, _w = RACE_VIEW_W, _hor = RACE_HORIZON;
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
                for (var _s = 0; _s < 2; _s++) if (!_done[_s] && riders[_s].air == "" && riders[_s].y < _o.y) { draw_rider(riders[_s], _cx, _cy); _done[_s] = true; }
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
        for (var _i = 0; _i < 44; _i++)
        {
            var _z = 0.35 + (_i mod 10) * 0.075;
            var _x = _i * 137.5 + sin(t * 0.015 + _i) * 22 - _cx * _z, _y = _i * 71.3 + t * (0.7 + _z) - _cy * _z * 0.5;
            _x = ((_x mod 420) + 420) mod 420 - 10;
            _y = ((_y mod 470) + 470) mod 470 - 10;
            draw_sprite_ext(spr_xmas_flake, 0, _x, _y, _z * 0.75, _z * 0.75, t * 0.8 + _i * 40, c_white, 0.35 + _z * 0.5);
        }

        // Streaks while it's boosted; the other snake's snow cloud.
        if (_p.boost_t > 0)
        {
            draw_set_alpha(0.6);
            for (var _i = 0; _i < 14; _i++)
            {
                var _x = (_i * 97 + (t div 4) * 53) mod RACE_VIEW_W, _y = RACE_VIEW_H - ((_i * 131 + t * 26) mod (RACE_VIEW_H - _hor));
                draw_line_width(_x, _y, _x, _y + 50, 2);
            }
            draw_set_alpha(1);
        }
        if (_p.fog_t > 0)
        {
            var _a = min(1, _p.fog_t / 40, (260 - _p.fog_t) / 20);
            for (var _i = 0; _i < 16; _i++)
            {
                var _x = (_i mod 4) * 118 + 24 + sin(t * 0.021 + _i * 2.1) * 34, _y = (_i div 4) * 82 + 190 + cos(t * 0.017 + _i * 1.3) * 26;
                draw_set_colour((_i mod 2 == 0) ? make_colour_rgb(205, 217, 251) : make_colour_rgb(238, 244, 255));
                draw_set_alpha(0.62 * _a);
                draw_circle(_x, _y, 58 + sin(_i * 5) * 14, false);
            }
            draw_set_alpha(1);
            draw_set_colour(c_white);
        }
    };

    /// How much of something shows this far down the view: it melts into the mountains' foot.
    static haze = function(_y) { return clamp((_y - RACE_HORIZON) / 34, 0, 1); };

    /// Winter Wonderland's night sky and mountains (see obj_xmas_back), behind the top of the slope.
    static draw_sky = function(_p, _cx)
    {
        var _w = RACE_VIEW_W, _h = RACE_HORIZON;
        var _c1 = make_colour_rgb(17, 22, 66), _c2 = make_colour_rgb(68, 88, 180);
        draw_rectangle_colour(0, 0, _w, _h + 4, _c1, _c1, _c2, _c2, false);
        for (var _i = 0; _i < 26; _i++)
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
                var _y = 26 + _k * 12 + sin(_v + t * 0.012) * 9 + sin(_v * 2.3 - t * 0.017) * 5;
                draw_vertex_colour(_q * _w, _y - 34, _col, 0);
                draw_vertex_colour(_q * _w, _y + 10, _col, 0.2 + 0.12 * sin(_v * 1.7 + t * 0.02));
            }
            draw_primitive_end();
        }
        gpu_set_blendmode(bm_normal);
        // (Each half's moon is clear of its HUD.)
        var _mx = 236 - _cx * 0.04, _my = 30, _moon = make_colour_rgb(255, 250, 210);
        draw_set_colour(_moon);
        draw_set_alpha(0.12);
        draw_circle(_mx, _my, 27, false);
        draw_set_alpha(1);
        draw_circle(_mx, _my, 19, false);
        draw_set_colour(make_colour_rgb(232, 222, 176));
        draw_circle(_mx - 6, _my - 5, 3.5, false);
        draw_circle(_mx + 7, _my + 4, 5, false);
        draw_set_colour(c_white);
        // (The mountains are far away: at half their size.)
        draw_sprite_ext(spr_xmas_bg_far, 0, -60 - _cx * 0.1 + sprite_get_xoffset(spr_xmas_bg_far) * 0.5, _h - 100 + sprite_get_yoffset(spr_xmas_bg_far) * 0.5, 0.5, 0.5, 0, c_white, 1);
        draw_sprite_ext(spr_xmas_bg_near, 0, -60 - _cx * 0.2 + sprite_get_xoffset(spr_xmas_bg_near) * 0.5, _h - 44 + sprite_get_yoffset(spr_xmas_bg_near) * 0.5, 0.5, 0.5, 0, c_white, 1);
    };

    /// The edge of the slope on side _s (-1 left, 1 right): deep white snow with its blue shadow, then
    /// the level's own frozen earth.
    static draw_bank = function(_s, _cx, _cy)
    {
        var _edge = RACE_EDGE + 8;
        for (var _y = floor((_cy + RACE_HORIZON) / 32) * 32; _y < _cy + RACE_VIEW_H; _y += 32)
        {
            var _top = max(0, _cy + RACE_HORIZON - _y);
            for (var _k = 0; _k < 4; _k++)
            {
                var _x = (_s > 0) ? _edge + _k * 32 : -_edge - (_k + 1) * 32;
                if (_x - _cx > RACE_VIEW_W || _x - _cx < -32) continue;
                draw_sprite_part_ext(spr_xmas_tiles, 0, (abs(_y / 32 + _k) mod 2 == 0) ? 64 : 96, _top, 32, 32 - _top, _x - _cx, _y + _top - _cy, 1, 1, c_white, 1);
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

    /// Something on the slope. (A gate is gold, and a present gone, once snake _p has had it.)
    static draw_thing = function(_o, _p, _cx, _cy)
    {
        var _x = _o.x - _cx, _y = _o.y - _cy, _a = haze(_y);
        if (_x < -100 || _x > RACE_VIEW_W + 100) return;
        switch (_o.kind)
        {
            case "edge": draw_sprite_ext(_o.spr, 0, _x, _y, _o.size, 1, 0, c_white, _a); break;
            case "pine": draw_shadow(_x, _y, 22, _a); draw_sprite_ext(spr_xmas_pine, 0, _x, _y + 4, 1, 1, 0, c_white, _a); break;
            case "rock": draw_shadow(_x, _y, 26, _a); draw_sprite_ext(spr_xmas_rock, 0, _x, _y + 5, _o.size, _o.size, 0, c_white, _a); break;
            case "log": draw_shadow(_x, _y + 2, 50, _a); draw_sprite_ext(spr_xmas_log, 0, _x, _y + 6, 1, 1, 0, c_white, _a); break;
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
            case "penguin":
                draw_shadow(_x, _y, 13, _a);
                draw_sprite_ext(spr_xmas_penguin, (_o.hit_t > 0) ? 2 : (t div 8) mod 2, _x, _y - 14, (_o.vx >= 0) ? 1 : -1, 1, 0, c_white, _a);
                break;
            case "gate":
                var _f = (_o.two[_p.pid] == 1) ? 2 : _o.size mod 2;
                draw_set_colour([make_colour_rgb(255, 90, 90), make_colour_rgb(63, 140, 255), make_colour_rgb(255, 216, 90)][_f]);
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
                draw_sprite_ext(spr_xmas_present, 0, _x, _y - 2 - abs(sin(t * 0.09 + _o.x)) * 6, 0.36, 0.36, 0, c_white, _a);
                break;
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

    static draw_rider = function(_p, _cx, _cy)
    {
        var _x = _p.x - _cx, _y = _p.y - _cy;
        if (_y < RACE_HORIZON || _y > RACE_VIEW_H + 90) return;
        var _a = haze(_y);
        var _skin = obj_game.xmas.snakes[_p.who];
        if (_p.crash_t > 0)
        {
            // Off its board, seeing stars: the face it makes when it's hurt.
            draw_shadow(_x, _y, 22, _a);
            draw_sprite_ext(spr_xmas_board, _p.who, _x + _p.face * 34, _y - 6, 1, 1, _p.face * 62, c_white, _a);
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
        var _z = _p.z * 0.7, _dx = dsin(_p.ang) * 24, _dy = dcos(_p.ang) * 24;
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
            draw_sprite_ext(spr_xmas_board, _p.who, _x - _dx * 0.4, _y - _z - _dy * 0.4, 1, 1, _p.ang + _turn, c_white, _a);
            draw_sprite_ext(_skin.ball, 0, _x - _dx * 0.4, _y - _z - _dy * 0.4 - 6, 1, 1, -_turn, c_white, _a);
            return;
        }
        var _f = (_p.air != "" || _p.boost_t > 0 || _p.time >= 0) ? 2 : ((t mod 170 < 8) ? 1 : 0);
        draw_sprite_ext(spr_xmas_board, _p.who, _x - _dx, _y - _z - _dy + 4, 1, 1, _p.ang, c_white, _a);
        xmas_draw_snake(_p.who, _x, _y - _z, _p.ang, _p.face, _f, 1, _p.angs, _p.tuck ? 6.5 : 9, _p.tuck ? 44 : 28, _a);
        hud_text(_x - _dx * 3.1, _y - _z - _dy * 3.1 - 10, "P" + string(_p.pid + 1), 0.3, fa_center, _skin.colour, _a);
    };

    /// Snake _p's half of the HUD, from _ox on, laid out like the levels' HUD.
    static draw_hud = function(_p, _ox)
    {
        var _g = obj_game;
        var _sn = _g.xmas.snakes[_p.who], _other = riders[1 - _p.pid];
        var _gold = make_colour_rgb(255, 230, 120);
        var _m = _ox + 160, _s = 320 / RACE_VIEW_W, _x = _ox + ((_p.pid == 0) ? 10 : 18);
        // Its place and its gates in a row, in the top corner (the time is between the halves).
        if (phase != "ready")
        {
            var _lead = _p.time >= 0 ? (_other.time < 0 || _p.time <= _other.time) : (_other.time < 0 && _p.y >= _other.y);
            var _px = (_p.pid == 0) ? 10 : 630, _al = (_p.pid == 0) ? fa_left : fa_right;
            hud_text(_px, 6, _lead ? "1ST" : "2ND", 0.62, _al, _lead ? _gold : c_white);
            if (_p.streak > 1) hud_text(_px, 34, "GATES x" + string(_p.streak), 0.34, _al, _gold);
        }
        // Its head and its speed, bottom left.
        draw_sprite_ext(_sn.head, 0, _x + 14, 340, 0.75, 0.75, 0, c_white, 1);
        hud_text(_x + 34, 328, string(round(_p.v * 14)) + " KM/H", 0.42);
        // Its present and the key for it, bottom right.
        var _ix = _ox + 284;
        draw_set_colour(make_colour_rgb(20, 24, 60));
        draw_set_alpha(0.6);
        draw_roundrect(_ix - 18, 316, _ix + 18, 352, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        if (_p.item >= 0)
        {
            var _sc = 0.85 + _p.item_t * 0.03;
            draw_sprite_ext(spr_xmas_item, _p.item, _ix, 334, _sc, _sc, 0, c_white, 1);
            hud_text(_ix, 301, act_text((_p.pid == 0) ? "p1" : "p2", "tongue"), 0.28, fa_center, _gold);
        }
        // The other snake, when it's out of this view: where, and how far.
        var _oy = (_other.y - _p.cam_y) * _s, _far = round(abs(_other.y - _p.y) / 20), _up = _oy < RACE_HORIZON * _s;
        if (phase == "go" && _other.time < 0 && _p.time < 0 && (_up || _oy > 384))
        {
            var _ax = clamp(_m + (_other.x - _p.cam_x) * _s, _ox + 100, _ox + 220), _ay = _up ? 62 : 330;
            draw_set_colour(make_colour_rgb(16, 26, 64));
            draw_triangle(_ax - 9, _ay + (_up ? -10 : 10), _ax + 9, _ay + (_up ? -10 : 10), _ax, _ay + (_up ? -21 : 21), false);
            draw_set_colour(_g.snakes[_other.who].colour);
            draw_triangle(_ax - 6, _ay + (_up ? -12 : 12), _ax + 6, _ay + (_up ? -12 : 12), _ax, _ay + (_up ? -19 : 19), false);
            draw_set_colour(c_white);
            draw_sprite_ext(_g.xmas.snakes[_other.who].head, 0, _ax, _ay + 2, 0.55, 0.55, 0, c_white, 1);
            hud_text(_ax + 16, _ay - 6, string(_far) + " M", 0.3);
        }
        // A snowball on its way to this snake.
        for (var _i = 0; _i < array_length(balls); _i++)
        {
            var _b = balls[_i];
            if (_b.to != _p.pid) continue;
            var _by = clamp((_b.y - _p.cam_y) * _s, 100, 312);
            if ((t div 6) mod 2 == 0) hud_text(clamp(_m + (_b.x - _p.cam_x) * _s, _ox + 30, _ox + 290), _by - 26, "!", 0.8, fa_center, make_colour_rgb(255, 90, 90));
            break;
        }
        if (_p.note_t > 0) hud_text(_m, 176 - (1 - min(1, _p.note_t / 30)) * 14, _p.note, 0.5, fa_center, _p.note_col, min(1, _p.note_t / 15));
        else if (_p.time >= 0) hud_text(_m, 178, race_time(_p.time), 0.5, fa_center, _gold);
        if (phase == "ready")
        {
            if (t < 30) hud_text(_m, 196, "GET READY!", 0.6, fa_center);
            else hud_text(_m, 186, string(3 - (t - 30) div 50), 1.5 - ((t - 30) mod 50) * 0.012, fa_center, _gold);
        }
    };

    /// Between the halves: the time, and a candy cane that shows how far down each snake is.
    static draw_middle = function()
    {
        draw_set_colour(make_colour_rgb(16, 26, 64));
        draw_rectangle(318, 0, 321, 360, false);
        draw_roundrect_ext(313, 38, 327, 330, 12, 12, false);
        draw_set_colour(c_white);
        draw_rectangle(315, 42, 324, 326, false);
        draw_set_colour(make_colour_rgb(226, 40, 60));
        for (var _y = 42; _y < 320; _y += 16)
        {
            draw_triangle(315, _y + 7, 324.5, _y, 324.5, _y + 8, false);
            draw_triangle(315, _y + 7, 324.5, _y + 8, 315, _y + 15, false);
        }
        draw_set_colour(c_white);
        hud_text(320, 8, race_time((phase == "ready") ? 0 : t), 0.5, fa_center);
        draw_sprite_ext(spr_xmas_cup, 0, 320, 352, 0.5, 0.5, 0, c_white, 1);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = riders[_i];
            var _y = 52 + clamp(_p.y / RACE_LEN, 0, 1) * 258, _s = (_i == 0) ? 1 : -1;
            draw_sprite_ext(obj_game.xmas.snakes[_p.who].head, 0, 320 - _s * 15, _y, _s * 0.55, 0.55, 0, c_white, 1);
        }
    };

    /// The results, like the end of Winter Wonderland.
    static draw_over = function()
    {
        var _g = obj_game, _gold = make_colour_rgb(255, 230, 120);
        var _in = min(1, over_t / 20);
        draw_set_colour(make_colour_rgb(20, 10, 50));
        draw_set_alpha(0.65 * _in);
        draw_rectangle(0, 0, 640, 360, false);
        draw_set_alpha(1);
        draw_set_colour(c_white);
        if (_in < 1) return;
        for (var _i = 0; _i < 4; _i++) xmas_lights(_i * 160, 4, _i * 160 + 160, 4, 14, 9);
        xmas_rainbow_text(320, 50, (winner == 2) ? "A DEAD HEAT!" : _g.snakes[riders[winner].who].name + " WINS!", 1);
        for (var _i = 0; _i < 2; _i++)
        {
            var _p = riders[_i], _sn = _g.xmas.snakes[_p.who], _won = winner == _i || winner == 2;
            var _x = 210 + _i * 220, _f = (_i == 0) ? 1 : -1, _s = _won ? 2.2 : 1.6;
            draw_sprite_ext(_sn.head, _won ? 2 : ((_p.time < 0) ? 3 : 0), _x, 178 - (_won ? abs(sin(_g.frame * 0.09)) * 14 : 0), _f * _s, _s, _won ? sin(_g.frame * 0.09) * 7 : 0, c_white, 1);
            if (_won) draw_sprite_ext(spr_xmas_cup, 0, _x - _f * 80, 206, 1, 1, 0, c_white, 1);
            hud_text(_x, 214, "P" + string(_i + 1) + " " + _sn.name, 0.5, fa_center, _sn.colour);
            hud_text(_x, 236, (_p.time < 0) ? "STILL UP THERE..." : race_time(_p.time), 0.42, fa_center, _won ? _gold : c_white);
        }
        var _md = _g.xmas.medals;
        hud_text(320, 266, "PETO " + string(_md[0]) + " - " + string(_md[1]) + " SOCKEE", 0.45, fa_center, _gold);
        if (over_t > 70 && (_g.frame div 25) mod 2 == 0) hud_text(320, 296, "ENTER: RACE AGAIN", 0.42, fa_center);
        if (over_t > 70) body_text(320, 324, "Esc: back to the Hiss-mas Games", make_colour_rgb(190, 210, 255), fa_center);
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
