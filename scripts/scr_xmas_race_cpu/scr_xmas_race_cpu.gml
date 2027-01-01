/// DOWNHILL HISS AGAINST THE COMPUTER: the snowboard race (scr_xmas_race) with Ari (see scr_xmas_cpu) as player 2.
///
/// HissRaceCpu is the ordinary race, but the player's view is as wide as the screen, as online. Only player 2's keys come from
/// decide(), which each step looks at the slope as a player would and says what it presses:
///  - every few steps he looks down the slope (look), no further than a player sees, and tries out in his head (ride) where he could
///    steer, tucked or not. What costs the least time he does (plan): a crash costs a lot, a flag or a ramp gives some back.
///  - what is low he hops over (hops), a bit too early or too late (slip); off a ramp he does tricks.
///  - a snowball he may see coming, and jump; a blizzard he may see coming, and get out of its way.
///  - his present he keeps for a while, until it's of use; and his tail throws snow at a snake close behind him.

/// How good he is: easy, normal and hard.
function xmas_race_cpu_skills()
{
    static _all =
    [
        // ahead: how far down the slope he looks (a player sees about 300), and think: steps between two looks; miss: how much of what
        // is in his way he only sees at the last moment (0 to 1); wide: how far off he steers; slip: steps his hops are off, at most twice
        // that; tuck: how much of the time he tucks; prize: how much he cares for flags, ramps and presents; tricks: how many he does off
        // a ramp, at most, and late: how often he begins one too late; use: steps he keeps a present (from, to); dodge: how many
        // snowballs and blizzards he sees coming; mean: how much he bumps, and throws snow with his tail; cocky: this far ahead he shows off instead of hurrying.
        { ahead: 120, think: 24, miss: 0.3,  wide: 17, slip: 6, tuck: 0,    prize: 0,    tricks: 1, late: 0.45, use: [240, 600], dodge: 0.15, mean: 0.1, cocky: 120 },
        { ahead: 155, think: 18, miss: 0.16, wide: 13, slip: 4, tuck: 0.05, prize: 0.25, tricks: 1, late: 0.25, use: [150, 420], dodge: 0.3,  mean: 0.3, cocky: 250 },
        { ahead: 200, think: 13, miss: 0.08, wide: 9,  slip: 3, tuck: 0.3,  prize: 0.6,  tricks: 2, late: 0.15, use: [90, 300],  dodge: 0.5,  mean: 0.6, cocky: 600 },
    ];
    return _all;
}

/// A race against him. _first: the player's snake; _level: how good he is (1 to 3); _seed: as for HissRace, whose own functions the race_... are.
function HissRaceCpu(_first, _level, _seed) : HissRace(_first, _seed) constructor
{
    view_w = XRACE_VIEW_W;
    tags = true;
    tag_size = 0.36;            // (he talks a lot)
    widen();
    minds = [];                 // what each snake has in mind, if the computer plays it
    for (var _i = 0; _i < 2; _i++) array_push(minds,
    {
        skill: xmas_race_cpu_skills()[_level - 1],
        list: [], ice: [],      // what he sees on the slope before him (see look)
        think: 5,               // steps until he looks again
        to: riders[_i].x, tuck: false,                  // what he does until then: where he steers, and if he tucks
        mood_t: 0, hurry: false,                        // if he likes to tuck now, and for how many steps more
        lead: 9,                // he hops this many steps before what's in his way
        flips: -1, late: false, // the tricks he still wants to do in this flight (-1: he isn't flying); if he begins one too late
        item: -1, keep_t: 0,    // his present, and steps he still keeps it
        ball: undefined, storm: undefined, sees_ball: false, sees_storm: false,     // what comes at him, and if he does anything about it
    });
    quip = "";                  // what Ari says, over his body...
    quip_t = 0;                 // ... and for how many steps more
    hushed = false;             // true while he does something too far away to be heard

    /// Chooses what each snake sees late.
    static blind_spots = function()
    {
        for (var _i = 0; _i < array_length(rows); _i++) for (var _k = 0; _k < array_length(rows[_i]); _k++)
            rows[_i][_k].miss = [random(1) < minds[0].skill.miss, random(1) < minds[1].skill.miss];
    };
    blind_spots();

    controls = function(_p) { return (_p.pid == 0) ? read_controls(0, 1) : decide(_p); };
    key_set = function(_p) { return "p1"; };
    label = function(_pid) { return (_pid == 0) ? "YOU" : "CPU"; };
    tag_of = function(_p) { return (_p.pid == 0) ? "YOU" : ((quip_t > 0) ? quip : obj_game.xmas.snakes[ARI].name); };
    award = function(_who) { obj_game.xmas.cpu_won[winner]++; };
    tally = function() { return xmas_cpu_score(); };

    // (Far away he isn't heard, but for what he sends.)
    static near = function() { return abs(riders[1].y - riders[0].y) < XRACE_NEAR; };
    heard_near = function(_p) { return phase == "go" && (_p.pid == 0 || near()); };
    sound = function(_name) { if (!hushed || _name == "throw_") obj_game.play_sfx(obj_game.sfx[$ _name]); };
    chime = function(_name) { if (!hushed || _name == "storm") xmas_sfx(_name); };

    race_move = move;
    move = function(_p)
    {
        if (_p.pid == 0) { race_move(_p); return; }
        if (quip_t > 0) quip_t--;
        var _racing = _p.time < 0;
        hushed = !near();
        race_move(_p);
        hushed = false;
        if (_racing && _p.time >= 0 && riders[0].time < 0) tell(riders[0], "ARI IS DOWN!", make_colour_rgb(255, 170, 120), 90);
    };

    // He has words of his own.
    race_tell = tell;
    tell = function(_p, _text, _col = c_white, _time = 70)
    {
        static _words =
        {
            go: ["EAT MY SNOW!", "OUT OF MY WAY!", "SEE YOU AT THE BOTTOM!"],
            ouch: ["WHO PLANTED THAT?", "STUPID TREE!", "OW! MY FANG!"],
            trip: ["I TRIPPED!", "WHO LEFT THAT THERE?"],
            splat: ["HEY!", "YOU'LL PAY FOR THAT!"],
            late: ["I MEANT TO DO THAT!", "THE RAMP MOVED!"],
            sorry: ["MELT, YOU LUMP!", "HE STARTED IT!"],
            got: ["ARI-VEDERCI!", "MOVE OVER!"],
            whoa: ["CHEATER!", "I'M TELLING GRANDMA!"],
            brr: ["C-C-COLD!", "MY GOATEE FROZE!"],
            eye: ["NICE FACE!", "HISS HISS HISS!"],
            gust: ["SO LONG, LITTLE SNAKE!", "BYE BYE!"],
            storm: ["CHILL OUT!", "WRAP UP WARM!"],
            trick: ["TEN OUT OF TEN!", "WATCH AND LEARN!"],
            missed: ["MISSED ME!", "TOO EASY!"],
            first: ["TOO SLOW!", "DID YOU STOP FOR LUNCH?"],
            second: ["IMPOSSIBLE!", "MY BOARD IS BROKEN!"],
        };
        race_tell(_p, _text, _col, _time);
        if (_p.pid == 0) return;
        var _key = "";
        switch (_text)
        {
            case "GO!": _key = "go"; break;
            case "OUCH!": _key = "ouch"; break;
            case "JUMP!": _key = "trip"; break;
            case "SPLAT!": _key = "splat"; break;
            case "TOO LATE!": _key = "late"; break;
            case "SORRY, SNOWMAN!": _key = "sorry"; break;
            case "GOTCHA!": _key = "got"; break;
            case "WHOA!": _key = "whoa"; break;
            case "BRRR!": _key = "brr"; break;
            case "BULLSEYE!": _key = "eye"; break;
            case "WHOOSH!": _key = "gust"; break;
            case "BLIZZARD!": _key = "storm"; break;
            case "TRICK!":
            case "DOUBLE TRICK!": _key = "trick"; break;
            case "DODGED!": _key = "missed"; break;
            case "FIRST!": _key = "first"; break;
            case "FINISHED!": _key = "second"; break;
        }
        if (_key == "") return;
        var _list = _words[$ _key];
        quip = _list[irandom(array_length(_list) - 1)];
        quip_t = 100;
    };

    draw = function()
    {
        draw_view(0, 0);
        if (phase == "over") { draw_over(); return; }
        if (!paused) draw_hud(riders[0], 0, 640, true);
        draw_middle(612);
        if (paused) draw_paused();
    };

    // ---------- What he presses ----------

    /// The keys snake _p presses in this step.
    static decide = function(_p)
    {
        var _c = { left: false, right: false, down: false, jump_pressed: false, jump_held: false, tongue: false, tongue_held: false, roll_held: false, boost: false, parry: false };
        if (phase != "go" || _p.time >= 0 || _p.crash_t > 0) return _c;
        var _b = minds[_p.pid], _sk = _b.skill, _it = riders[1 - _p.pid];
        if (--_b.mood_t <= 0) { _b.mood_t = irandom_range(90, 200); _b.hurry = random(1) < _sk.tuck; }
        var _easy = _it.time < 0 && _p.y - _it.y > _sk.cocky;
        watch(_p, _b);
        if (--_b.think <= 0)
        {
            _b.think = _sk.think + irandom(2);
            look(_p, _b);
            plan(_p, _b, _b.hurry, _easy);
        }
        var _turn = turn_to(_b.to, _p.x, _p.ang);
        if (_turn < 0) _c.left = true;
        if (_turn > 0) _c.right = true;
        _c.down = _b.tuck;
        if (jumps(_p, _b)) { _c.jump_pressed = true; _c.jump_held = true; }
        _c.tongue = uses(_p, _b, _it, _easy);
        // (His tail's snow flies about 200 back.)
        var _gap = _p.y - _it.y;
        if (_p.air == "" && _p.brake_t == 0 && _it.time < 0 && _it.crash_t == 0 && _gap > 80 && _gap < 190 && abs(_it.x - _p.x + dsin(_p.ang) * _gap) < 30 && random(1) < _sk.mean * 0.05) _c.parry = true;
        return _c;
    };

    /// Which way to turn to get to _to, from _x, when it points to _ang: -1, 0 or 1.
    static turn_to = function(_to, _x, _ang)
    {
        var _want = clamp((_to - _x) * 1.3, -54, 54);
        return (_want > _ang + 3) ? 1 : ((_want < _ang - 3) ? -1 : 0);
    };

    /// About 0, mostly less than _by away from it, and never more than twice that.
    static off = function(_by) { return (random_range(-1, 1) + random_range(-1, 1)) * _by; };

    /// If snake _p jumps now: over something low, over a snowball, or for a trick.
    static jumps = function(_p, _b)
    {
        if (_p.air == "ramp")
        {
            if (_b.flips < 0) { _b.flips = irandom_range(min(1, _b.skill.tricks), _b.skill.tricks); _b.late = random(1) < _b.skill.late; }
            if (_p.trick_t > 0 || _b.flips == 0) return false;
            // (Steps until it's down.)
            var _left = (_p.vz + sqrt(max(0, sqr(_p.vz) + 0.34 * _p.z))) / 0.17;
            if (_b.late ? (_left > 20) : (_left < RACE_TRICK + 4)) return false;
            _b.flips--;
            return true;
        }
        _b.flips = -1;
        if (_p.air != "" || _p.hit_t > 0) return false;
        if (_b.sees_ball && !is_undefined(_b.ball))
        {
            var _o = _b.ball, _go = max(9, _p.v + 4), _dir = point_direction(_o.x, _o.y, _p.x, _p.y);
            // (How fast it comes nearer.)
            var _by = _go - (lengthdir_x(1, _dir) * dsin(_p.ang) + lengthdir_y(1, _dir) * dcos(_p.ang)) * _p.v;
            if ((point_distance(_o.x, _o.y, _p.x, _p.y) - _go - 6) / max(1, _by) < 9) return true;
        }
        if (!hops(_p.x, _p.y, _p.ang, _p.v, _b.list, _b.lead)) return false;
        _b.lead = max(2, 9 + round(off(_b.skill.slip)));
        return true;
    };

    /// True if what is low lies in the way, no more than _lead steps ahead.
    static hops = function(_x, _y, _ang, _v, _list, _lead)
    {
        var _vx = dsin(_ang) * _v, _vy = max(0.1, dcos(_ang) * _v), _most = _y + _vy * _lead;
        for (var _i = 0; _i < array_length(_list); _i++)
        {
            var _o = _list[_i];
            if (_o.y > _most) return false;
            if (_o.high > 0 && _o.high < 20 && _o.y > _y && abs(_x + _vx * (_o.y - _y) / _vy - _o.x) < _o.w + 4) return true;
        }
        return false;
    };

    /// Snake _p keeps an eye on what comes at it.
    static watch = function(_p, _b)
    {
        var _ball = undefined, _storm = undefined;
        for (var _i = 0; _i < array_length(balls); _i++) if (balls[_i].to == _p.pid) _ball = balls[_i];
        for (var _i = 0; _i < array_length(storms); _i++) if (storms[_i].to == _p.pid && !storms[_i].hit && (storms[_i].y - _p.y) * storms[_i].dir < 40) _storm = storms[_i];
        if (_b.ball != _ball) { _b.ball = _ball; _b.sees_ball = random(1) < _b.skill.dodge; }
        if (_b.storm != _storm) { _b.storm = _storm; _b.sees_storm = random(1) < _b.skill.dodge; }
    };

    /// If snake _p uses its present now. _easy: it's so far ahead that it's in no hurry.
    static uses = function(_p, _b, _it, _easy)
    {
        if (_b.item != _p.item) { _b.item = _p.item; _b.keep_t = irandom_range(_b.skill.use[0], _b.skill.use[1]); }
        if (_p.item < 0 || _p.item_t >= 24 || --_b.keep_t > 0) return false;
        if (_p.item == 1) return !_easy && _p.boost_t == 0 && _p.air == "" && abs(_p.ang) < 25;
        if (_it.time >= 0 || _it.crash_t > 0 || _it.safe_t > 20) return false;
        if (_p.item == 0) return point_distance(_p.x, _p.y, _it.x, _it.y) < RACE_BALL_FAR * 0.9;
        return abs(_p.x - _it.x) < 50 && abs(_p.y - _it.y) < 800;
    };

    // ---------- Where he goes ----------

    /// What snake _p sees on the slope before it: list, from the top down: { x, y, w (half as wide as it is to touch), high (so high a
    /// snake gets over it; 0: nothing to run into), kind }; and the ice.
    static look = function(_p, _b)
    {
        _b.list = [];
        _b.ice = [];
        var _end = _p.y + _b.skill.ahead;
        for (var _i = max(0, (_p.y - 60) div RACE_ROW); _i <= min(array_length(rows) - 1, (_end + 60) div RACE_ROW); _i++)
        {
            var _row = rows[_i];
            for (var _k = 0; _k < array_length(_row); _k++)
            {
                var _o = _row[_k];
                if (_o.kind == "edge" || _o.kind == "tape" || _o.y > _end) continue;
                if (_o.kind == "ice") { array_push(_b.ice, _o); continue; }
                if (_o.y < _p.y - 10) continue;
                var _w = 0, _high = 0;
                switch (_o.kind)
                {
                    case "pine": _w = 15; _high = 60; break;
                    case "rock": _w = 23 * _o.size; _high = 14; break;
                    case "log": _w = 56 * _o.size; _high = 8; break;
                    case "snowman": if (_o.hit_t > 0) continue; _w = 21; _high = 38; break;
                    case "gate": _w = 40; break;
                    case "ramp": _w = 42; break;
                    case "gift": if (_o.two[_p.pid] == 1) continue; _w = 20; break;
                }
                // (Some of it he only sees at the last moment.)
                if (_high > 0 && _o.miss[_p.pid] && _o.y - _p.y > 60) continue;
                array_push(_b.list, { x: _o.x, y: _o.y, w: _w, high: _high, kind: _o.kind });
            }
        }
    };

    /// Chooses where snake _p steers now. _tuck: it may tuck; _easy: it's far ahead, and shows off, from one side to the other.
    static plan = function(_p, _b, _tuck, _easy)
    {
        var _ways = [_b.to, _p.x], _all = [];
        for (var _x = -156; _x <= 156; _x += 26) array_push(_ways, _x);
        for (var _i = 0; _i < array_length(_b.list); _i++) if (_b.list[_i].high == 0) array_push(_ways, _b.list[_i].x);
        // (If it's all the same, he goes on as he was.)
        for (var _i = 0; _i < array_length(_ways); _i++) array_push(_all, { to: _ways[_i], time: ride(_p, _b, _ways[_i], false) - ((_i == 0) ? 1.5 : 0) + abs(_ways[_i] - _p.x) * 0.005 });
        array_sort(_all, function(_a, _b) { return sign(_a.time - _b.time); });
        var _best = _all[0], _far = 0;
        _b.tuck = false;
        if (_easy)
        {
            for (var _i = 0; _i < array_length(_all); _i++)
            {
                var _w = _all[_i];
                if (_w.time < _all[0].time + 16 && abs(_w.to - _p.x) > _far) { _far = abs(_w.to - _p.x); _best = _w; }
            }
        }
        else if (_tuck) for (var _i = 0; _i < 4; _i++)
        {
            // (Tucked he turns less: only the best ways are worth a thought.)
            var _time = ride(_p, _b, _all[_i].to, true);
            if (_time < _best.time) { _best = { to: _all[_i].to, time: _time }; _b.tuck = true; }
        }
        _b.to = clamp(_best.to + off(_b.skill.wide), -RACE_SIDE + 4, RACE_SIDE - 4);
    };

    /// How many steps snake _p needs to the end of what it sees if it steers to _to, as move does it; what gets in its way costs more,
    /// and what makes it faster gives some back.
    static ride = function(_p, _b, _to, _tuck)
    {
        var _x = _p.x, _y = _p.y, _z = _p.z, _vz = _p.vz, _v = _p.v, _ang = _p.ang, _kick = _p.kick, _air = _p.air, _boost = _p.boost_t, _slow = _p.slow_t, _safe = _p.safe_t;
        var _list = _b.list, _len = array_length(_list), _ices = array_length(_b.ice), _end = _p.y + _b.skill.ahead, _from = 0, _cost = 0, _n = 0;
        var _it = riders[1 - _p.pid], _vx2 = dsin(_it.ang) * _it.v, _vy2 = dcos(_it.ang) * _it.v;
        var _meets = _it.time < 0 && _it.crash_t == 0 && _p.safe_t == 0 && abs(_it.y - _y) < 120;
        var _storm = _b.sees_storm ? _b.storm : undefined, _prize = _b.skill.prize;
        while (_y < _end && _n < 110)
        {
            _n++;
            var _icy = false;
            if (_air == "") for (var _i = 0; _i < _ices; _i++)
            {
                var _o = _b.ice[_i];
                if (sqr((_x - _o.x) / 80) + sqr((_y - _o.y) / 42) < 1) _icy = true;
            }
            // Turning, and the speed.
            var _turn = turn_to(_to, _x, _ang);
            if (_turn != 0) _ang = clamp(_ang + _turn * ((_air != "") ? 1.8 : (_icy ? 0.7 : (_tuck ? 1.7 : 3.4))), -62, 62);
            else if (!_icy && _air == "") _ang = approach(_ang, 0, 1.3);
            var _sin = dsin(_ang), _cos = dcos(_ang);
            if (_air == "")
            {
                var _aim = _tuck ? RACE_TUCK : RACE_BASE;
                if (_icy) _aim += 0.8;
                if (_boost > 0) _aim = RACE_BOOST;
                _aim *= 0.5 + 0.5 * _cos;
                if (abs(_x) > RACE_SIDE) _aim *= 0.6;
                if (_slow > 0) _aim *= RACE_BLIZ_SLOW;
                _v = approach(_v, _aim, (_aim < _v) ? 0.09 : ((_boost > 0) ? 0.3 : 0.075));
            }
            _boost--;
            _slow--;
            _safe--;
            _kick *= 0.9;
            var _was = _y;
            _x = clamp(_x + _sin * _v + _kick, -RACE_EDGE, RACE_EDGE);
            _y += _cos * _v;
            if (_air != "")
            {
                _z += _vz;
                _vz -= (_air == "ramp") ? 0.17 : 0.22;
                if (_z <= 0 && _vz < 0) { _z = 0; _vz = 0; _air = ""; }
            }
            else if (hops(_x, _y, _ang, _v, _list, 9)) { _air = "hop"; _vz = 3.7; }
            // What it touches.
            while (_from < _len && _list[_from].y < _was - 12) _from++;
            for (var _i = _from; _i < _len; _i++)
            {
                var _o = _list[_i];
                if (_o.y > _y + 10) break;
                var _dx = abs(_x - _o.x);
                if (_o.high == 0)
                {
                    if (_was >= _o.y || _y < _o.y || _dx > _o.w) continue;
                    if (_o.kind == "gate") _cost -= 24 * _prize;
                    else if (_o.kind == "gift") { if (_z < 30) _cost -= 16 * _prize; }
                    else if (_air == "") { _cost -= 28 * _prize; _air = "ramp"; _z = 4; _vz = 4.6 + _v * 0.2; }
                    continue;
                }
                if (_z >= _o.high || _safe > 0) continue;
                if (_dx < _o.w + 2)
                {
                    if (_o.kind == "snowman") { if (_was < _o.y && _y >= _o.y) { _cost += 30; _v *= 0.4; } }
                    else return _cost + _n * 0.4 + 110 + (_end - _y) / 5;
                }
                else if (_dx < _o.w + 9 && _was < _o.y && _y >= _o.y) _cost += 8;
            }
            if (!is_undefined(_storm) && abs(_x - _storm.x) < RACE_BLIZ_W / 2 + 12 && abs(_y - _storm.y - _n * ((_storm.dir > 0) ? 12 : -8)) < 60) { _cost += 70; _storm = undefined; }
            // The other snake: bumped into from the side, it's thrown round. (It mustn't come the other way.)
            if (_meets && abs(_it.y + _vy2 * _n - _y) < 20)
            {
                var _side = _it.x + _vx2 * _n - _x;
                if (abs(_side) < 24)
                {
                    _meets = false;
                    _cost += ((_sin * _v - _vx2) * sign(_side) > 0.5) ? -30 * _b.skill.mean : 12;
                }
            }
        }
        return _cost + _n + ((_y < _end) ? (_end - _y) / 3 : 0) + max(0, abs(_x) - 140) * 0.2;
    };
}
